# Code Style

Below you will find some information regarding the project's code style. Following these guidelines is crucial to keeping a consistent codebase.

## Project Structure

This project follows the following structure:

* A development environment can be found in the `dev` folder.
* Documentation generation and data can be found in the `documentation` folder.
* Development scripts can be found inside `scripts`.

* AWS related services can be found inside `src/common/aws`.
* Application constants are in `src/common/constants`.
* Generic utilities are in `src/common/utils`.

* Database models, schemas, services and SQL scripts can be found inside `src/db`.
* Serverless function implementations are located in `src/functions`.
* Serverless function handlers, which are specified in the `serverless.yml` template are located in `src/handlers`.
* Local-only functions can be found in `src/local`.

Typically, when creating a new endpoint, one should consider that:

* Database service function should be placed inside `src/db/entity/entitySubtypeService.ts`.
* Serverless function implementation should follow the same structure as the endpoint URL path, being `src/functions/entity/subEntity/functionName.ts`.
* Serverless function handler should share the same subdirectory structure as the function itself, being `src/handlers/entity/subEntity/functionName.ts`.

If a function is not used necessarily as an actual endpoint, then it should be placed in a folder prepended with the `_` character. An example of this can be found in the:

* `src/functions/_auth` folder for authentication related functions.
* `src/functions/_cognito` folder for Cognito related functions.
* `src/functions/_cron` folder for cronjobs.
* `src/functions/_manuallyInvoked` folder for manually invoked lambdas. There's an explanation on what this means in the [Internet Access in Lambda](./internet-access-lambda.md) page.

## Models and Schemas

When creating new entities in the database such as tables or views, you should create the relevant models (and schemas if applies) to have adequate typing inside the application.

Models are generally TypeScript `type`s and will have the entity name in `PascalCase` followed by word `Model`. Models are placed inside the `src/db/models` folder in the respective file that conveys what entity this model is for. A model file may contain other models or helper types.

For a table `Transformation` you would normally create a model named `TransformationModel`. An example of what a model can look like is shown below:

```ts
export type PartialUserModel = {
  username: string,
  given_name: string,
  family_name: string,
  email: string,
  picture: string,
  bio: string | null,
  sub: string,
  role: UserRole,
  socials_linkedin: string | null
}
```

> Notice that in this case, `PartialUser` is actually the name of a SQL view.

If you have entities that can be created or updated by a user, it is necessary to create a [Joi](https://joi.dev/api/) schema. Typically you will need to create two schemas, one for entity creation and another one for updating. Naming convention is similar to the models, they should be in `PascalCase` and end with `CreateSchema` or `UpdateSchema`.

Schemas are placed inside the `src/db/schemas` folder and should be included in a file that conveys what entity they're meant to validate.

An example create and update schemas can be seen here:

```ts
export const UserCreateSchema = Joi.object<UserModel>({
  email: Joi.string().email().max(256).trim().required(),
  given_name: Joi.string().min(1).max(45).trim().required(),
  family_name: Joi.string().min(1).max(45).trim().required()
});

export const UserUpdateSchema = Joi.object<UserModel>({
  email: Joi.string().email().max(256).trim(),
  given_name: Joi.string().min(1).max(45).trim(),
  family_name: Joi.string().min(1).max(45).trim()
});
```

Since entity updating is generally done through a `PATCH` endpoint call, updatable properties are rarely `required()` since the API will update the relevant columns in the appropriate table, meaning that the whole row of information is not necessary.

## Database SQL for DDLs

Inside the `src/db/sql` folder you'll find some SQL scripts separated by DDL type. These files should include the necessary instructions to initialize the database. Keep in mind that these DDL statements are written in a way that would initialize an empty database and not overwrite an existing one, meaning that you should use statements such as `CREATE TABLE IF NOT EXISTS`, `CREATE OR REPLACE VIEW`, `INSERT INTO * ON CONFLICT DO UPDATE`, etc...

These SQL scripts are used in the deployment process and are always executed against the database on each successful deployment. If you make changes to the database directly, you should add those changes into these scripts directly into the DDL statement.

For example, if you have a table `MyTable` such as:

```sql
CREATE TABLE IF NOT EXISTS MyTable (
  id INT NOT NULL PRIMARY KEY,
  col1 VARCHAR(45)
);
```

And you execute inside the database:

```sql
ALTER TABLE MyTable ADD COLUMN col2 INT;
```

You should update the definition of `MyTable` in the `tables.sql` file as such:

```sql
CREATE TABLE IF NOT EXISTS MyTable (
  id INT NOT NULL PRIMARY KEY,
  col1 VARCHAR(45),
  col2 INT
);
```

The same logic applies for views, functions, stored procedures, etc...

## Database Service Code

When creating an endpoint that needs to access the database, you should create (or use an existing) service function inside the `src/db/services` folder. This folder contains sub-folders that separates services by their entity and group closely related services by the file level.

If you create a new service file, make sure to import the database connection with:

```ts
import db from '@common/aws/rds/rdsPostgresClient';
```

### Service Function Structure

Your typical database service function should be structured in the following way:

```ts
export const findPublicUserByUsername = async (username: string): Promise<PublicUserModel | null> => {
  console.info(`Finding public user ${username}...`); // Some logging to let the service know what is trying to be fetched.

  const query = 'SELECT * FROM "PublicUser" WHERE username = $1'; // A prepared statement.

  // We wrap the database query in a try-catch.
  try {
    return await db.oneOrNone<PublicUserModel>(query, [username]); // We await the query (despite the promise being returned) so it can be handled by the try-catch here.
  } catch (error) {
    console.error(`Error finding public user ${username}.`); // Some logging to let the service know what was trying to be fetched.
    throw error; // Re-throw the error to be handled elsewhere.
  }
};
```

You should always log at the beginning what is trying to be fetched and log when an error occurs from inside this function.

Error handling is typically done at a higher level when calling this function, which is why we re-throw the error when it occurs.

All database service functions should be `async` and should use `try-catch` inside of them, queries should always be `await`ed, even if they're returned in the function (to ensure that the `catch` block executes if the query fails).

### Tasks and Transactions

In the case that you need to run multiple queries from the same function, you should instead return a `await db.task(async (t) => { ... })` as shown below:

```ts
export const findPublicUserByUsername = async (username: string): Promise<PublicUserModel | null> => {
  console.info(`Finding public user ${username}...`); // Some logging to let the service know what is trying to be fetched.

  // We wrap the database query in a try-catch.
  try {
    return await db.task(async (t) => {
      const query1 = 'SELECT * FROM "PublicUser" WHERE username = $1'; // A prepared statement.
      const query2 = 'SELECT * FROM "PublicUser" WHERE username = $1'; // A prepared statement.

      return {
        user1: await t.oneOrNone<PublicUserModel>(query1, [username]),
        user2: await t.oneOrNone<PublicUserModel>(query2, [username])
      }
    }); // We await the query (despite the promise being returned) so it can be handled by the try-catch here.
  } catch (error) {
    console.error(`Error finding public user ${username}.`); // Some logging to let the service know what was trying to be fetched.
    throw error; // Re-throw the error to be handled elsewhere.
  }
};
```

This ensures the same connection is used for these queries.

In the case that your function needs to do multiple mutations, you should instead use `await db.tx(async (t) => { ... })`. This behaves similarly as `db.task()` but wraps the inner queries in a transaction to ensure atomicity of these instructions. You should always prefer `db.tx()` over `db.task()` if your queries include any that do any sort of mutation to the database.

```ts
export const deletePublicUserByUsername = async (username: string): Promise<PublicUserModel | null> => {
  console.info(`Deleting public user ${username}...`); // Some logging to let the service know what is trying to be fetched.

  // We wrap the database query in a try-catch.
  try {
    return await db.tx(async (t) => {
      const query1 = 'SELECT * FROM "PublicUser" WHERE username = $1'; // A prepared statement.
      const query2 = 'DELETE FROM "PublicUser" WHERE username = $1'; // A prepared statement.

      const user = await t.oneOrNone<PublicUserModel>(query1, [username]);
      await t.none(query2, [username])

      return user;
    }); // We await the query (despite the promise being returned) so it can be handled by the try-catch here.
  } catch (error) {
    console.error(`Error deleting public user ${username}.`); // Some logging to let the service know what was trying to be fetched.
    throw error; // Re-throw the error to be handled elsewhere.
  }
};
```

> This is just an example, in case of a `DELETE` that needs to return the information you should use `RETURNING *` at the end of the query to avoid having to achieve this in two SQL queries.

### Column Sets for Updating Tables

In order to update rows in a table with dynamic columns, a [`ColumnSet`](https://vitaly-t.github.io/pg-promise/helpers.ColumnSet.html) is used. This is a helper function that will create the correct update statement based on the properties passed into the function.

To use this, you should import the `UpdateSchema` for the table entity you wish to update and create the column set helper as such:

```ts
import db, { pgp } from '@common/aws/rds/rdsPostgresClient';
import { SelfUserUpdateSchema } from '@schemas/UserSchema';
import { getKeysFromSchema } from '@common/utils/schema';
import { optional } from '@db/utils';

const userColumnSet = new pgp.helpers.ColumnSet(getKeysFromSchema(SelfUserUpdateSchema).map((key) => {
  return optional(key);
}));
```

This column set can then be consumed in a `UPDATE` SQL query in the following way:

```ts
export const updateUserByEmail = async (email: string, user: Partial<UserModel>): Promise<UserModel> => {
  console.info(`Updating user ${email}...`);

  const query = `${pgp.helpers.update(user, userColumnSet, 'User')} WHERE email = $1 RETURNING *`;
  try {
    return await db.one(query, [email]);
  } catch (error) {
    console.error(`Error updating user ${email}.`);
    throw error;
  }
};
```

Notice particularly the `query` variable. In here, we use `pgp.helpers.update(objectWithUpdatedProperties, columnSet, tableName)` and carry on with the rest of the prepared statement. At the end, `query` will have the appropriate `UPDATE tableName SET property = value` statement that will allow us to update only the specified columns of the affected rows. This implies that the property name of the `objectWithUpdatedProperties` corresponds to the column name to be updated.

### Pagination

When implementing a function that supports pagination, you should use the `createPagination()` util inside the function and add two queries, one to get the total count of rows that satisfy the query and another one that actually gets the data from the query with the appropriate `OFFSET` and `LIMIT` values.

An example of this can be seen below:

```ts
import { createPagination, PaginationRequest, WithPagination } from '@common/utils/pagination';

// The function receives a `paginationRequest` object which is passed from the request object in the endpoint handler.
// The function returns a `WithPagination` type that wraps the result type.
export const listPartialUsers = async (paginationRequest: PaginationRequest): Promise<WithPagination<PartialUserModel[]>> => {
  console.info('Listing partial users...');

  try {
    // Multiple queries, we use a task.
    return await db.task(async (t) => {
      const countQuery = 'SELECT count(*) as total FROM "User"'; // A query that gets the count of users.
      const count = await t.one(countQuery);
      const total = parseInt(count.total, 10);

      const pagination = createPagination(paginationRequest.start, total, paginationRequest.limit); // We create the pagination object.

      const query = 'SELECT * FROM "PartialUser" ORDER BY username ASC OFFSET $1 LIMIT $2'; // The actual data query.

      // We return an object of this shape with the result object and the pagination object.
      return {
        result: await t.manyOrNone(query, [pagination.currentIndex, paginationRequest.limit]),
        pagination
      };
    });
  } catch (error) {
    console.error('Error listing partial users.');
    throw error;
  }
};
```

## Endpoint Code

As mentioned above, the endpoint code is usually divided by:

1. Some models/schemas for the entities.
2. A database service function that communicates with the database.
3. A serverless function implementation that handles the endpoint.
4. A serverless function handler that calls the implementation and composes it with some middleware if necessary.
5. An entry inside `serverless.yml` that includes the function handler.

### Example Endpoint

Let's see the example of the [listUsers](https://el-bid.github.io/transformar-docs/api/develop/#tag/Users/operation/listUsers) endpoint.

#### Model

First, we create a model inside `src/db/models/UserModel.ts`.

```ts
export type PartialUserModel = {
  username: string,
  given_name: string,
  family_name: string,
  email: string,
  picture: string,
  bio: string | null,
  sub: string,
  role: UserRole,
  socials_linkedin: string | null
}
```

#### Database Service

We then create the database service that will list all of the partial users inside `src/db/services/users/userService.ts`.

```ts
export const listPartialUsers = async (paginationRequest: PaginationRequest): Promise<WithPagination<PartialUserModel[]>> => {
  console.info('Listing partial users...');

  try {
    return await db.task(async (t) => {
      const countQuery = 'SELECT count(*) as total FROM "User"';
      const count = await t.one(countQuery);
      const total = parseInt(count.total, 10);

      const pagination = createPagination(paginationRequest.start, total, paginationRequest.limit);

      const query = 'SELECT * FROM "PartialUser" ORDER BY username ASC OFFSET $1 LIMIT $2';
      return {
        result: await t.manyOrNone(query, [pagination.currentIndex, paginationRequest.limit]),
        pagination
      };
    });
  } catch (error) {
    console.error('Error listing partial users.');
    throw error;
  }
};
```

> Note that this service requires a pagination request object. You'll see in the function implementation and handler how this is passed.

#### Serverless Function Implementation

We now create the function implementation in `src/functions/users/listUsers.ts`.

```ts
import { HttpRequestHandlerWithPagination } from '@common/aws/lambda/types';
import { LambdaResponseBuilder } from '@common/aws/lambda/response';
import { LambdaHttpRequest } from '@common/aws/lambda/httpWrapper';
import { listPartialUsers } from '@services/users/userService';

const handler: HttpRequestHandlerWithPagination<LambdaHttpRequest> = async (req) => {
  const model = await listPartialUsers(req.pagination);
  return new LambdaResponseBuilder()
    .withData(model)
    .build();
};

export default handler;
```

In here you can see that we import a type named `HttpRequestHandlerWithPagination` which has a `pagination` object inside of `req`. This object contains the required information that the service needs in order to paginate the request.

We then proceed to return a `new LambdaResponseBuilder().build()` object. This returns the data in the appropriate shape to ensure all requests have the same structure.

The type of the `handler` function and/or the `req` object is subject to change depending on what middleware is used to compose this handler. More information regarding this will be shown right below.

#### Serverless Function Handler

Now, we can create the function handler in `src/handlers/users/listUsers.ts`.

```ts
import { APIGatewayV2InputEvent, ValidHttpPromise } from '@common/aws/lambda/types';
import httpWrapper from '@common/aws/lambda/httpWrapper';
import { withPagination } from '@common/aws/lambda/middleware';
import listUsers from '@functions/users/listUsers';
import { DEFAULT_LISTING_LIMIT } from '@common/constants/user';

export const handler = async (event: APIGatewayV2InputEvent): ValidHttpPromise => {
  return httpWrapper(
    withPagination(
      listUsers, DEFAULT_LISTING_LIMIT
    ), event);
};
```

In every case, the handler should return `httpWrapper(functionName, event)`. If you need to add middleware, feel free to wrap `functionName` with the appropriate middleware. You should check the `src/common/aws/lambda/middleware.ts` file for more information on what middleware is available to you.

#### `serverless.yml` Entry

Finally, we create an entry inside the `serverless.yml` file inside the `functions` object with the following:

```yaml
listUsers:
  handler: src/handlers/users/listUsers.handler
  name: ${param:RESOLVED_SERVICE_NAME}-listUsers
  description: List all users.
  iamRoleStatementsName: ${param:RESOLVED_SERVICE_NAME}-role-listUsers
  iamRoleStatementsInherit: true
  vpc:
    securityGroupIds:
      - !Ref DatabaseVpcSecurityGroup
    subnetIds:
      - !Ref PrivateSubnet1
      - !Ref PrivateSubnet2
  events:
    - httpApi:
        path: /users
        method: GET
```

The name of this object describes what the endpoint does. It cannot be too long, so you may need to truncate some words in certain cases. The name of the object, the `name` property and the `iamRoleStatementsName` should share the same name. In this case, the object name is `listUsers`, the `name` property has a value of `${param:RESOLVED_SERVICE_NAME}-listUsers` and the `iamRoleStatementsName` property has a value of `${param:RESOLVED_SERVICE_NAME}-role-listUsers`. You should not remove the prefixes in the last two.

The `handler` value should be the location of your function handler. In this case, it is `src/handlers/users/listUsers.handler` because we created a function handler in the `src/handlers/users/listUsers.ts` file. The `.handler` at the end refers to the named export `handler` inside this file.

The `vpc` object should be included if your function communicates with the database. You can remove this object if this is not the case for your function.

The `events` object describes what events should trigger this function. In the case of an HTTP endpoint, the event should always be something along the lines of:

```yaml
- httpApi:
    path: /users
    method: GET
```

You may change the `path` value to the actual path that the endpoint will respond from and the HTTP method in the `method` value.

This examples shows an endpoint that does not need any sort of authentication. If the endpoint does need authentication, you should add the following inside this `httpApi` object:

```yaml
authorizer:
  name: cognitoAuthorizer
```

If your endpoint has "optional" authentication, meaning that it can authenticate unauthenticated requests as "guest", you should use:

```yaml
authorizer:
  name: optionalAuthorizer
```

> Keep in mind that "optional" authentication is not the same as no authentication. For endpoints that do not need to know who is the requesting user, no authentication should do the trick. In the case of endpoints that may need information of the requesting user (but can still accept requests without knowing who the requesting user is) should use `optionalAuthorizer`.

## Up Next

* [Check out how to document endpoints](./documenting-endpoints.md).
* [Jump straight to learn how to develop endpoints that need Internet access](./internet-access-lambda.md).
* [Jump straight to check how the Database is structured](./database.md).
