# Documenting Endpoints

Below you will find some information regarding how to document your endpoints. Following these guidelines is crucial to keeping a consistent and documented codebase.

## Some Information

This API follows as much as possible the [OpenAPI](https://www.openapis.org/) specification for documenting REST APIs through a custom implementation of a documentation generation script.

This documentation generation script creates the [documentation site](https://el-bid.github.io/transformar-docs/api/develop) "automatically" based on some files that describe what the endpoint does and its specificities.

The documentation for this application is all located inside the `documentation` folder and you would typically need to modify only the `documentation/routes` and `documentation/schemas` folders alongside the `documentation/documentation.ts` file. The rest of the files are used by the generator script. If you do need to edit the generation script, make sure to use TDD as the generation script contains unit tests.

## Documenting an Endpoint

Documenting an endpoint is done through these two steps:

1. Create a `RouteData` file inside `documentation/routes` folder.
2. Import the `RouteData` created previously and add it to the exported object in the `documentation/documentation.ts` file.

This process is explained below.

The `RouteData` interface is the following:

```ts
interface RouteData {
  path: string
  method: 'get' | 'put' | 'post' | 'delete' | 'patch'
  summary: string
  description: string
  throws?: HttpError[]
  success: {
    code: number
    schema?: SchemaName
    isArray?: boolean
    binaryType?: string
  },
  pathParams?: PathParam[]
  queryParams?: QueryParam[]
  bodySchema?: SchemaName
  tokenRequired: boolean | 'optional'
}

interface PathParam {
  name: string
  description: string
  type: 'string' | 'number'
}

interface QueryParam {
  name: string
  description: string
  required: boolean
  type: 'string' | 'boolean' | 'number'
  isArray: boolean
}
```

* `path` refers to the URL path that the endpoint is accessible from.
* `method` refers to the HTTP method that the endpoint responds to.
* `summary` is a really short description of what the endpoint does.
* `description` is a more detailed description of what the endpoint does. You can include Markdown text inside.
* `throws` is an array of `HttpError` instances that your endpoint handler may throw. For example, if your endpoint throws a `ResourceNotFoundError()` you should include it here.

* `success.code` refers to the HTTP status code of the successful response (typically `200` or `201`).
* `success.schema` is the name of the schema that represents the response of the endpoint.
* `success.isArray` should be set to true if the result response is an array of schemas. (This is generally false for paginated requests because they return and object and not an array).
* `success.isBinaryType` is the MIME type of the response in case it is binary. For example, `text/csv` if your response returns CSV content.

* `pathParams.name` the name of the path parameter (a path parameter is the dynamic parameter in a URL, i.e `/users/:username`, `username` is the path parameter).
* `pathParams.description` a description of the path parameter.
* `pathParams.type` whether the path parameter is a string or a number.

* `queryParams.name` the name of the query parameter (a query parameter is the parameter appended at the end of the URL starting with `?` and chained with `&`, i.e `/transformations?q=QUERY&page=1`, both `q` and `page` are query parameters).
* `queryParams.description` a description of the query parameter.
* `queryParams.required` whether the query parameter is required or not.
* `queryParams.type` the type of the query parameter.
* `queryParams.isArray` whether the query parameter can come as an array or not.

* `bodySchema` refers to the schema that the request body should follow.
* `tokenRequired` whether the request requires authentication or not. If the request does not have an authorizer, set this to `false`, if it has a `cognitoAuthorizer`, set this to `true`, if it uses the `optionalAuthorizer` then set this to `'optional'`. If `tokenRequired` is anything other than `false` then `throws` should include a `UnauthorizedError()` instance.

Include this information regarding your endpoint and the generator script will use this data to generate the correct entry in the documentation site.

When creating schemas for the documentation generation, you should create them in the adequate file inside the `documentation/schemas` folder. Make sure to export them from their file and then re-export them in `documentation/schemas/index.ts` file. If you don't do this, Typescript will complain when trying to add the schema name in the `bodySchema` or `success.schema` properties in the `RouteData` object.

### Example Documentation

Up next you will find the example of the [listUsers](https://el-bid.github.io/transformar-docs/api/develop/#tag/Users/operation/listUsers) endpoint's documentation.

#### Documentation Schema

This endpoint will return an object that follows the schema `PaginatedPartialUserSchema`, whose definition can be found in the `documentation/schemas/UserSchema.ts` file as such:

```ts
export const PartialUserSchema = Joi.object<PartialUserModel>({
  email: Joi.string().email().max(256).trim().required(),
  sub: Joi.string().max(256).required(),
  username: Joi.string().min(3).max(20).disallow(...FORBIDDEN_USERNAMES).pattern(VALID_USERNAME_REGEX).lowercase().trim().required(),
  given_name: Joi.string().min(1).max(45).trim().required(),
  family_name: Joi.string().min(1).max(45).trim().required(),
  role: Joi.string().allow(...USER_ROLES).max(45).required(),
  picture: Joi.string().uri().max(256).trim().required(),
  socials_linkedin: Joi.string().max(256).allow(null).allow('').default(null),
  bio: Joi.string().max(1000).allow(null).allow('').default(null)
});

export const PaginatedPartialUserSchema = createSchemaWithPagination(PartialUserSchema);
```

> Keep in mind that this schema **IS NOT** used for validation and serves only documentation purposes. These schemas are used to generate examples for the documentation site.

#### Route Data

The `RouteData` object file for this endpoint will be saved in `documentation/routes/users/listUsers.ts`.

```ts
import HttpStatus from 'http-status-codes';
import { RouteData } from '../../types';
import { BadRequestError } from '@common/aws/lambda/error';

const data: RouteData = {
  path: '/users',
  method: 'get',
  summary: 'List all users.',
  description: 'Get a list of all the users registered in the platform ordered by username.',
  throws: [
    new BadRequestError('')
  ],
  success: {
    code: HttpStatus.OK,
    schema: 'PaginatedPartialUserSchema'
  },
  queryParams: [
    {
      name: 'page',
      description: 'The page of users to get. Defaults to `1` if not provided.',
      type: 'number',
      required: false,
      isArray: false
    }
  ],
  tokenRequired: false
};

export default data;
```

In this case, we see that this request can be called with the following request:

```text
GET $API_URL$/users?page=1
```

#### `documentation/documentation.ts` Entry

Now, inside the `documentation/documentation.ts` file, import your endpoint route in an organized manner. By "organized" we mean that you should try to follow as much the structure that is already present. Imports in this file are separated by groups and are imported in the order that they're used below. Since this file imports a lot of these route data files, it is important to keep this tidiness to avoid problems in the future.

Importing this file would look like:

```ts
// Users
import listUsers from './routes/users/listUsers';
```

The `// Users` comment above corresponds to the name of the subgroup that this endpoint belongs to. This is explained below.

This file contains two important objects that you need to understand `groups` and `documentationData.paths`:

```ts
const groups: Record<string, string[]> = {};
const documentationData = {
  paths: {}
};
```

The `groups` object defines group sections that are displayed in the sidebar of the documentation site. The name of the group corresponds to the key of this object. These groups will include subgroups which are specified as arrays as the value for the group key. Subgroups are the sub-sections that are expandable in the sidebar of the documentation site.

Now, the `documentationData.paths` object, you will find nested objects. The key of each of these nested objects must be the same as any of the subgroups specified above. The value of this is a nested object that contains the route data object.

In the current example, the `listUsers` endpoint corresponds to the group `Users` and the subgroup `Users` which means that inside the `documentationData.paths` object there will be an entry as such:

```ts
paths: {
  ...,

  'Users': {
    ...,
    listUsers,
    ...
  },

  ...
}
```

## Up Next

* [Check out how to develop endpoints that need Internet access](./internet-access-lambda.md).
* [Jump straight to check how the Database is structured](./database.md).
