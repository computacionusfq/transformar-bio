# Internet Access in Lambda

Below you will find some information regarding how to create lambda functions that need access to the Internet.

> This section is subject to deletion if a [NAT Gateway](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-nat-gateway.html) is added to the stack.

## Why?

In order to use an [RDS](https://aws.amazon.com/rds/) instance in AWS, a [VPC](https://aws.amazon.com/vpc/) service is [required](https://stackoverflow.com/a/34212058). This means that lambda functions must be inside the same VPC as the database in order to consume it. VPCs are networks that do not have outbound routes to the Internet by default which means that accessing the Internet from these lambdas is not possible. The opposite is not true however, which means that resources outside the VPC may connect to resources inside the VPC through public subnets. This limitation can be surpassed by using a [NAT Gateway](https://docs.aws.amazon.com/vpc/latest/userguide/vpc-nat-gateway.html).

However, this project does not make use of this service because it's cost is 15x more than what the current cost of the project is. Until the project scales enough to justify the operational costs that this implies, accessing the Internet from lambda functions will have to follow a workaround which is explained below.

## Manually Invoked Functions

In the [Code Style](./code-style.md) page you may have noticed that it was briefly mentioned about the existence of a folder named `src/functions/_manuallyInvoked`. These functions are lambda functions that **do not** have access to the Internet but they're called from within other lambda functions that **do**.

Manually invoked functions are just a fancy nomenclature that this project adopted for lambda functions that do not have any events that trigger them and that instead are invoked through the AWS API.

Typically these manually invoked functions should have the following inside their files:

```ts
import { createLambdaInvoke, createManualInvokeResponse, ManualInvokeResponse, safeLambda } from '@common/aws/lambda/manualInvoke';
import { stage } from '@common/constants/app';

export type LambdaEvent = SomeTypeHere;

export type LambdaResult = SomeOtherTypeHere;

// Lambda name should be the same as specified in the serverless.yml lambda information.
const lambdaName = `${process.env.APP_STACK_NAME}-${stage}-LAMBDA_NAME`;

// Execute the lambda below by calling this.
export const lambdaInvoke = createLambdaInvoke<LambdaEvent, LambdaResult>(lambdaName);

// This function is included in serverless.yml, it should not be called directly, use the invoker above.
export const lambda = safeLambda(async (event: LambdaEvent): Promise<ManualInvokeResponse<LambdaResult>> => {
  return createManualInvokeResponse(data as SomeOtherTypeHere);
});
```

Some types for the lambda event and the result are necessary. They should be used in the `lambdaInvoke` function and `lambda` definition.

The exported `lambda` function is the function that will be executed in the lambda that **does not** have Internet access. You would generally call here any database service that you need. The function should be wrapped by the `safeLambda` function which handles any error that may occur inside the defined function and returns it as a result object with the following shape:

```ts
{
  success: false,
  error: {
    name: 'ErrorName',
    message: 'Error message.'
  }
}
```

The `lambdaName` variable must be the name of the lambda in the `name` property of the lambda object in the `serverless.yml` file. The prefix of the lambda name is already covered by the `${process.env.APP_STACK_NAME}-${stage}` bit, you should replace the `LAMBDA_NAME` with the actual name of your lambda.

In order to call this function from a lambda function that **does** have Internet access, use the `invokeLambda()` function. The call to this function will return an object with the following shape:

```ts
{
  success: true,
  result: data as SomeOtherTypeHere
}
```

If the function throws, it will return an object of the following shape:

```ts
{
  success: false,
  error: {
    name: 'ErrorName',
    message: 'Error message.'
  }
}
```

## Middleware that Can't Be Used

Some of the middleware that is currently defined make use of the database to query some information for the request, notably the user that requests the resource. Since the endpoint lambda will have Internet access it won't be able to communicate with the database.

For this reason, if your endpoint handler uses the `withUser`, `withOptionalUser`, or `withUserRole` you should instead use `withAuth` (if applies) and instead get the requesting user object or do any validation against the database from within the manually invoked lambda.

## `serverless.yml` Entry

Thus far, we have seen that endpoints that need Internet access require two lambdas: the endpoint handler which has Internet access, and a manually invoked lambda that does not have Internet access.

These functions would be added inside the `functions` object of the `serverless.yml` file as such.

(As an example of the endpoint that handles transformation publishing):

```yaml
manPublishTransformationAwCur:
  handler: src/functions/_manuallyInvoked/transformations/publishTransformationAwaitingCuration.lambda
  name: ${env:APP_STACK_NAME}-${env:DEVELOPMENT_STAGE}-manPublishTransformationAwCur
  description: Manually invoked lambda for publishing a transformation awaiting curation.
  iamRoleStatementsName: ${env:APP_STACK_NAME}-${env:DEVELOPMENT_STAGE}-manPublishTransformationAwCur
  iamRoleStatementsInherit: true
  vpc:
    securityGroupIds:
      - !Ref DatabaseVpcSecurityGroup
    subnetIds:
      - !Ref PrivateSubnet1
      - !Ref PrivateSubnet2

commitOngCurForUserById:
  handler: src/handlers/curations/ongoing/commitOngoingCurationForUserById.handler
  name: ${param:RESOLVED_SERVICE_NAME}-commitOngCurForUserById
  description: Commit an ongoing curation for an unpublished transformation in IN_CURATION state.
  iamRoleStatementsName: ${param:RESOLVED_SERVICE_NAME}-role-commitOngCurForUserById
  iamRoleStatementsInherit: true
  events:
    - httpApi:
        path: /curations/ongoing/{id}/commit
        method: POST
        authorizer:
          name: cognitoAuthorizer
```

Notice how `manPublishTransformationAwCur` does have the `vpc` object while `commitOngCurForUserById` does not. This difference is what defines whether the lambda has access to the Internet or not. If the `vpc` object is present in the lambda definition, then the lambda **does not** have Internet access.

Keep in mind that `manPublishTransformationAwCur` does not have an `event` object, meaning that the only way to invoke this function is through the `invokeLambda()` function.

## Up Next

* [Check out how the Database is structured](./database.md).
