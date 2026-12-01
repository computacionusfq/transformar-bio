# Code Style

Below you will find some information regarding the project's code style. Following these guidelines is crucial to keeping a consistent codebase.

## Component Structure

This project follows the following structure:

* Any third-party style sheet should be imported in the `src/index.js` file.
* Any `ContextProvider` should be included in the `src/App.jsx` file.
* Page components should be placed inside `src/pages/pageName/PageComponent.jsx`.
* Components used only in a certain page should be placed inside `src/components/pageName/componentName/Component.jsx`.
* Components used in multiple places should be placed inside `src/components/common/componentName/Component.jsx`.
* Form components should be placed inside `src/components/forms/formName/FormComponent.jsx`.
* Form control components should be placed inside `src/components/common/form/componentName/Component.jsx`.

Component folder names should be in `camelCase` and component files should be in `PascalCase` and should have a `.jsx` extension.
Inside each component folder there should be a `index.js` file that proxy exports the relevant components inside the folder.

Following this structure ensures that the code remains consistent.

Inside any component, it is recommended to organize the imports in the following way:

1. Anything from the `react` package.
2. Any React component that comes from a third-party library.
3. Any React hook that comes from a third-party library.
4. Local React components.
5. Local React hooks.
6. Anything else.

## Component Code

As mentioned before, component folder names should be in `camelCase` and component files should be in `PascalCase` and should have a `.jsx` extension.
Inside each component folder there should be a `index.js` file that proxy exports the relevant components inside the folder.

### Example Component

Let's say we want to create a common component named `MyComponent`.

We should then create a folder named `src/components/common/myComponent` and inside this folder we will create the following files:

* `MyComponent.jsx`: This file will contain the code relevant to the component itself.
* `index.js`: This file will proxy export the component. (More on this later.)
* `index.scss`: This file will contain any styles relevant to this component.

>This folder may contain more components if they're closely related to `MyComponent` (for example, sub-components).
>
> The `index.scss` file is not required if the component does not need any custom styles.

#### myComponent/MyComponent.jsx

Let's create the component itself first.

```js
import React, { useState } from 'react';
import PropTypes from 'prop-types';

const MyComponent = ({ name }) => {
  const [count, setCount] = useState(0);

  const handleButtonClick = () => {
    setCount(count + 1);
  };

  return (
    <div className="my-style">
      <p>
        Hello there {name}!
      </p>
      <button onClick={handleButtonClick}>
        You have clicked this button {count} times.
      </button>
    </div>
  );
};

MyComponent.propTypes = {
  name: PropTypes.string.isRequired
};

export default MyComponent;
```

This is a simple component that greets the user specified with the `name` prop. It also includes a button that when clicked will update the counter
inside.

This example illustrates how the prop types are defined using `PropTypes`, and how event handlers should be defined inside the component with a name that begins with `handle`.

#### myComponent/index.js

As mentioned before, this component proxy exports `MyComponent.jsx`. What this means is that this file should import `MyComponent` and then re-export it.

Why? Because this way we can have components inside their own folder and keep them inside a file with a relevant name and not with `index.jsx`. This way,
when we import this component we will use:

```js
import MyComponent from './components/common/myComponent';
```

Instead of:

```js
import MyComponent from './components/common/myComponent/MyComponent';
```

With that been said, the content of this `index.js` file would be:

```js
import MyComponent from './MyComponent';

export default MyComponent;
```

#### myComponent/index.scss

Since our component has some styles associated to it, we need to create this file.

An example of what these styles could look like is:

```scss
.my-style {
  text-align: center;

  p {
    color: red;
  }

  button {
    font-weight: 700;
    color: gray;
  }
}
```

In order to include these styles, it is necessary to add an import of this file inside the `src/styles/main.scss` file.

```scss
@import '../components/common/myComponent
```

Import order does matter and generally should be kept as:

1. Common components
2. Form components
3. Pages (`src/pages`)

## Page Code

As with components, pages should also be located in their respective folders with the folder name being in `camelCase` and
the page component file in `PascalCase` with a `.jsx` extension. Inside this folder there should also be a `index.js` file
that proxy exports the page component.

### Example Page

For the sake of example, let's say we want to create a page named `MyPage`.

We should then create a folder named `src/pages/myPage` and inside this folder we will create the following files:

* `MyPage.jsx`: This file will contain the code relevant to the page itself.
* `index.js`: This file will proxy export the page component.
* `index.scss`: This file will contain any styles relevant to the page.

> The `index.scss` file is not required if the page component does not need any custom styles.

#### myPage/MyPage.jsx

Let's create the page component itself first.

```js
import React from 'react';
import useTitle from '../../hooks/title';

const MyPage = () => {
  const { t } = useLocale();
  useTitle(t('page_titles.my_page'));

  return (
    <div className="my-page">
      This is my cool page.
    </div>
  );
};

export default MyPage;
```

This is a simple page that simply says "This is my cool page.".

> Notice the `t()` function passed to `useTitle()`. This hook will update the title of the page with a string located in the `src/i18n/strings` resource folder. We still haven't seen how this project tackles [Localization](#localization) so keep reading, it will then be explained.

Additionally, an entry inside `src/i18n/strings/en.js` will be inserted, inside the `PAGE_TITLES` object, with the key:

```text
'page_titles.my_page'
```

And with a value that should include the title of the page, which will be then displayed in the browser's window and tab.

#### myPage/index.js

As it is the case for regular components, page components need to be proxy exported too. This file should then look like this:

```js
import MyPage from './MyPage';

export default MyPage;
```

#### myPage/index.scss

Since our page component has some styles associated to it, we need to create this file.

An example of what these styles could look like is:

```scss
.my-page {
  text-align: center;
  color: white;
  padding: 2rem;
}
```

In order to include these styles, it is necessary to add an import of this file inside the `src/styles/main.scss` file.

```scss
@import '../pages/myPage
```

This import should be added at the end of the file because we want to import page styles at the end.

#### Adding to the Router

Once the page component has been created, it is time to add it to the router.

Currently, all routes are located in the `src/constants/routes.js` file and are separated by access type.
If the route is accessible by any user (whether they're logged in or not) then the route should be inside
the `PUBLIC_ROUTES` object. Otherwise, if the user should be logged in to see the page, then add the
route inside `PROTECTED_ROUTES`.

Additionally, if your route is dynamic, meaning that it has a parameter in it, then create a function inside
the `DYNAMIC_PUBLIC_ROUTES` or `DYNAMIC_PRIVATE_ROUTES` that returns the route with the parameter applied to it.

Once this is done, we can now import the page component inside our router and add a `<Route>` that renders
this page component.

For this, enter the `src/router/Router.jsx` file and modify it to import your page component:

```js
import MyPage from '../pages/myPage';
```

And add the route to it.

* If the page is public, then add the route like this:

```js
<Route path={PUBLIC_ROUTES.myPage} element={<MyPage />} />
```

* If it's protected, then add the route like this:

```js
<Route element={<ProtectedRoute allowed={signedIn} redirectPath={PUBLIC_ROUTES.login} />}>
    {/* ... */}
    <Route path={PROTECTED_ROUTES.myPage} element={<MyPage />} />
</Route>
```

* If the route is dynamic and public, then add the route like this:

```js
<Route path={DYNAMIC_PUBLIC_ROUTES.myPage(':param')} element={<MyPage />} />
```

* If the route is dynamic and protected, then add the route like this:

```js
<Route element={<ProtectedRoute allowed={signedIn} redirectPath={PUBLIC_ROUTES.login} />}>
    {/* ... */}
    <Route path={DYNAMIC_PROTECTED_ROUTES.myPage(':param')} element={<MyPage />} />
</Route>
```

## Localization

You may have come across the weird string passed to the `useTitle()` hook in [myPage/MyPage.jsx](#mypagemypagejsx). This string is nothing more than
a key that maps to an actual string that will be displayed on the page.

Why? Localization.

### Adding Strings

To add strings to the localizations service, open the `src/i18n/strings` folder and access the file that you wish to edit. In this case, the default locale is English, so the file that we will update is `en.js`. You should however try to edit the other translation files to avoid having to mass update them later on.

In here, you will find multiple objects. Each object serves as a way to organize these strings by type.

Each key should be well structured so it can clearly reflect where it is being used.

Generally, the key should have this structure:

```text
<type>.<component>.<name>
```

The naming can be a bit subjective and maybe confusing, but as long as it extensively describes its usage it should be fine.

The values of these strings should be in [ICU Format](https://unicode-org.github.io/icu/userguide/format_parse/messages/). This allows for dynamic variables to be inserted, including modifying the text in cases where plural and singular versions differ.

For example, if you want to include a variable named `name` inside a text, you can do so by defining it as:

```text
"Hello, my name is {name}."
```

### Using Strings

Using these strings inside the components is as easy as importing the `useLocale()` hook and calling the `t()` function with the key of the string to use.

```js
import useLocale from '../../hooks/i18n';

const { t } = useLocale();
t('common.my_string.text')
```

In the case that `common.my_string.text` includes a variable named `name` inside it, you can include an object in the `t()` call to include all the named
variables in the resulting text.

```js
t('common.my_string.text', { name: 'my name' })
```

## Using the API

To use the API, a service file should be created inside the `src/services/api` folder, or use an already existing one. Services are separated by the type
of entities that are used.

Methods are separated in two, one method that makes the API call and the other one that returns an object with a key associated to the data fetched, and the function reference of the method that makes the API call.

Why? This project uses [TanStack Query](https://tanstack.com/query/v4) to cache the responses.

### Example Request

Let's say we want to create a `GET` request to the `/transformations/:id` endpoint.

In this case, since we're talking about a `transformation` we should check the `TransformationService.js` file.

Inside, we should create two methods as such:

```js
async #getPublishedTransformation(id, lang) {
  try {
    const response = await this.client.instance.get(`/transformations/published/${id}`, {
      params: { lang }
    });
    return response.data.data;
  } catch (error) {
    this.client.handleResponseError(`Error fetching published transformation ${id} with language ${lang}.`, error);
  }
}

getPublishedTransformation(id, lang) {
  return {
    key: ['transformations', 'published', id, lang],
    fn: () => this.#getPublishedTransformation(id, lang)
  };
}
```

In this case, `#getPublishedTransformation()` fetches the transformation data through the Axios instance in `this.client.instance` and returns the response.
The `getPublishedTransformation()` returns an object with the key that will be used to cache this response and with a function reference that will actually
fetch the data. This will be visited again in [making requests inside components](#making-requests-inside-components).

### Making Requests Inside Components

Components that make requests should only do requests and present the data obtained through another component who's responsibility is to display this data.

An example of what type of components could make fetch requests would be pages since technically they shouldn't render any visuals which should be rendered by other components instead.

Anyways, let's use the above example to make a request that will get the data for a particular transformation.

The page component that displays the transformation data should then import the following hooks and components:

```js
import { useQuery } from '@tanstack/react-query';
import Loading from '../../components/common/loading';
import RequestErrorMessage from '../../components/common/requestErrorMessage';
import useApi from '../../hooks/api';
```

And can then make the requests inside like:

```js
const TransformationPage = () => {
  const { client } = useApi();
  const request = client.transformation.getPublishedTransformation(id); // ID could be acquired through the router params with useParams().
  const { isLoading, error, data: transformation } = useQuery(request.key, request.fn);

  if (isLoading) {
    return (
      <Loading />
    );
  }

  if (error) {
    return (
      <RequestErrorMessage header="Error Title" error={error} />
    );
  }

  return (
    <MyTransformation transformation={transformation} />
  );
};
```

Notice how in this case, this component does not render anything visual with the data, it instead renders `<MyTransformation>` which in itself
is the one responsible of rendering the transformation data.

## Creating Forms

Forms are an essential part of any web application and they can be quite cumbersome to implement them in a clean and modular way.
In this project, the following structure is used for any form.

1. A form component named `MyForm.jsx` will do any of the requests necessary to fetch data or to upload the form data. This component
will render the next component.
2. A form logic component named `MyFormLogic.jsx` will do any sort of validation prior to sending data, it will define the structure
of the data that will be uploaded. This component will render the next component.
3. A form view component named `MyFormView.jsx` will do the actual rendering of the form.
4. An `index.js` file that will proxy export `MyForm.jsx` and any other component that should be exported as well.

This ensures that the components follow a proper separation of concerns.

Any form should be placed in its own folder inside `src/components/forms`.

### Example Form

Let's check an example. Let's say we want to create a form named `MyForm`.

For this, let's create a folder inside `src/components/forms` named `myForm`.

#### myForm/MyForm.jsx

Let's define the component that will do all the requests.

```js
import React from 'react';
import { useMutation } from '@tanstack/react-query';
import MyFormLogic from './MyFormLogic';
import useApi from '../../../hooks/api';

const MyForm = () => {
  const { client } = useApi();
  const request = client.transformation.postMyData();
  const mutation = useMutation(request.key, request.fn);

  const handleSubmit = async (data: MyData) => {
    await mutation.mutateAsync(data);
  };

  return (
    <MyFormLogic onSubmit={handleSubmit} />
  );
};

export default MyForm;
```

This assumes a `postMyData()` method exists in `client.transformation` as a service. This is obviously not the case and is only here
as an illustration.

#### myForm/MyFormLogic.jsx

Now, it's time to implement the logic component that will validate that the data inserted is correct.

```js
import React, { useState } from 'react';
import PropTypes from 'prop-types';
import { useForm, SubmitHandler } from 'react-hook-form';
import { joiResolver } from '@hookform/resolvers/joi';
import Joi from 'joi';
import MyFormView from './MyFormView';
import useLocale from '../../../hooks/i18n';

const CreateMyDataSchema = Joi.object({
  name: Joi.string().min(1).trim().required()
    .messages({
      'string.min': 'my_form.errors.name.min',
      'any.required': 'my_form.errors.name.required',
      'string.empty': 'my_form.errors.name.required'
    }),
  age: Joi.number().integer().positive().required()
    .messages({
      'number.base': 'my_form.errors.age.base',
      'number.positive': 'my_form.errors.age.positive',
      'any.required': 'my_form.errors.age.required'
    })
});

const MyFormLogic = ({ onSubmit }) => {
  const { t } = useLocale();

  const form = useForm({
    mode: 'onSubmit',
    resolver: joiResolver(CreateMyDataSchema)
  });
  const [error, setError] = useState(null);

  const handleSubmit = async (data: MyData) => {
    try {
      await onSubmit(data);
    } catch (error) {
      setError(error);
    }
  };

  return (
    <MyFormView form={form} onSubmit={handleSubmit} error={error} />
  );
};

MyFormLogic.propTypes = {
  onSubmit: PropTypes.func.isRequired
};

export default MyFormLogic;
```

Notice how the `CreateMyDataSchema` contains localized string keys in the `messages()` method. This `messages()` method
will define the validation error messages of the [Joi](https://joi.dev/api/) schema used.

In this case, inside the `src/i18n/strings/en.js` file we should add the following strings:

```js
'my_form.errors.name.min': 'Your name should be at least 1 character long.',
'my_form.errors.name.required': 'Your name is required.',
'my_form.errors.age.base': 'Your age should be an integer.',
'my_form.errors.age.positive': 'Your age should be a positive integer.',
'my_form.errors.age.required': 'Your age is required.',
```

Needless to say, notice the structure of these keys. We already covered on why it was important to keep a concise naming
convention for these keys.

In this case, these keys convey the following information:

1. They are used in `MyForm` because of the `my_form`.
2. They are used in error messages because of the `errors`.
3. They are used in the `name` and `age` fields because of the `name` and `age`.
4. They represent a specific error because of the `min`, `required`, `base` and `positive`.

#### myForm/MyFormView.jsx

Lastly, we need to create the form view.

```js
import React from 'react';
import PropTypes from 'prop-types';
import { Form, Button } from 'semantic-ui-react';
import RequestErrorMessage from '../../common/requestErrorMessage';
import useLocale from '../../../hooks/i18n';
import useFormHelper from '../../../hooks/formHelper';

const MyFormView = ({ form, onSubmit, error }) => {
  const { t } = useLocale();
  const { handleChangeNoValidation, handleBlurValidate, resolveError } = useFormHelper(form);
  const { handleSubmit, formState: { isSubmitting } } = form;

  return (
    <Form onSubmit={handleSubmit(onSubmit)}>
      <RequestErrorMessage error={error} />

      <Form.Input
        name="name"
        type="text"
        label={t('my_form.name.label')}
        onChange={handleChangeNoValidation}
        onBlur={handleBlurValidate}
        error={resolveError('name')}
      />

      <Form.Input
        name="age"
        type="number"
        label={t('my_form.age.label')}
        onChange={handleChangeNoValidation}
        onBlur={handleBlurValidate}
        error={resolveError('age')}
      />


      <Button type="submit" loading={isSubmitting}>
        {t('my_form.buttons.submit.label')}
      </Button>
    </Form.Input>
  );
};

MyFormView.propTypes = {
  form: PropTypes.shape({
    handleSubmit: PropTypes.func.isRequired,
    formState: PropTypes.shape({
      isSubmitting: PropTypes.bool.isRequired
    }).isRequired
  }).isRequired,
  onSubmit: PropTypes.func.isRequired
  error: PropTypes.shape({})
};

MyFormView.defaultProps = {
  error: null
};

export default MyFormView;
```

In this case, what ties the form control with the data it controls is the `name` prop. Notice that the `name` prop is the same as the one we defined in the
`CreateMyDataSchema`.

`handleChangeNoValidation()` and `handleBlurValidate()` are just functions exported by the `useFormHelper()` hook that allow to validate the data once the
user loses focus on the input. There are other functions inside this hook that will help you validate user input, the ones used in the example are not the only ones.

This file also takes into account that the following strings need to be added in `src/i18n/strings/en.js`:

```js
'my_form.name.label': 'Your Name',
'my_form.age.label': 'Your Age',
'my_form.buttons.submit.label': 'Submit',
```

#### myForm/index.js

Finally, we can proxy export the `MyForm.jsx` component:

```js
import MyForm from './MyForm';

export default MyForm;
```

## Up Next

* [Check out how you can deploy this application on AWS](../deployment/aws-deploy.md).
