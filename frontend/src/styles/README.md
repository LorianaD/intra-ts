# IntraVerse — Custom CSS Framework

## 1. Introduction

IntraVerse uses a custom CSS framework inspired by the utility-first approach of Tailwind CSS.

The framework is built with native CSS, without requiring an external CSS framework.

Its main objectives are:

- Maintain a consistent visual identity.
- Reuse existing styles across multiple pages.
- Reduce CSS duplication.
- Simplify frontend development.
- Support responsive layouts.
- Provide a foundation for light and dark themes.
- Improve code readability and maintainability.

---

## 2. Folder structure

```text
styles/
├── README.md
├── main.css
├── base/
│   ├── fonts.css
│   ├── reset.css
│   ├── typography.css
│   └── variables.css
├── components/
│   ├── buttons.css
│   ├── dividers.css
│   └── forms.css
├── pages/
│   └── login.css
└── utilities/
    ├── colors.css
    ├── effects.css
    ├── layout.css
    ├── responsive.css
    └── spacing.css
```

| Folder | Purpose |
| --- | --- |
| `base/` | Global styles and design tokens |
| `components/` | Reusable interface components |
| `utilities/` | Small, reusable CSS classes |
| `pages/` | Page-specific styles |

The `main.css` file imports all shared styles.

---

## 3. Getting started

Import `main.css` into your HTML page.

```html
<link rel="stylesheet" href="./src/styles/main.css" />
```

All shared components and utility classes are now
available in the HTML document.

If a page requires specific styles, import its stylesheet
after `main.css`.

```html
<link rel="stylesheet" href="./src/styles/main.css" />
<link rel="stylesheet" href="./src/styles/pages/login.css" />
```

The paths must be adapted to the location of your HTML file.

Do not import every CSS file individually.

---

## 4. Design tokens

Design tokens are reusable values defined as CSS custom
properties in `base/variables.css`.

They centralize:

- Colors
- Gradients
- Spacing
- Border radius
- Shadows
- Font families

Always reuse existing variables instead of hardcoding
values in new stylesheets.

### Example

Avoid:

```css
.card {
    background-color: #FFFFFF;
    padding: 16px;
    border-radius: 12px;
}
```

Prefer:

```css
.card {
    background-color: var(--color-surface);
    padding: var(--space-4);
    border-radius: var(--radius-md);
}
```

This makes the application easier to maintain and
allows shared values to change in one place.

### 4.1. Color palette

| Variable | Default value | Purpose |
| --- | --- | --- |
| `--color-primary` | `#0070E0` | Primary actions |
| `--color-secondary` | `#FF7A45` | Brand accent |
| `--color-background` | `#F5F7FB` | Page background |
| `--color-surface` | `#FFFFFF` | Component background |
| `--color-border` | `#E4E7EE` | Borders |
| `--color-text-primary` | `#111827` | Main text |
| `--color-text-muted` | `#6B7280` | Secondary text |
| `--color-success` | `#12A150` | Success states |
| `--color-danger` | `#E5484D` | Error states |
| `--color-warning` | `#F5A524` | Warning states |

### 4.2. Spacing scale

The framework uses a progressive spacing scale.

Pixel equivalents assume a root font size of 16px.

| Token | Value | Pixels |
| --- | --- | --- |
| `--space-1` | 0.25rem | 4px |
| `--space-2` | 0.5rem | 8px |
| `--space-3` | 0.75rem | 12px |
| `--space-4` | 1rem | 16px |
| `--space-5` | 1.5rem | 24px |
| `--space-6` | 2rem | 32px |
| `--space-7` | 3rem | 48px |
| `--space-8` | 4rem | 64px |

These values are shared by padding, margin, gap,
width, height and square dimension utilities.

### 4.3. Border radius

| Variable | Value |
| --- | --- |
| `--radius-sm` | 0.5rem |
| `--radius-md` | 0.75rem |
| `--radius-lg` | 1.5rem |
| `--radius-full` | 9999px |

### 4.4. Typography

The main font family is Inter.

Local variable font files support font weights
from 100 to 900.

Arial and sans-serif are used as fallback fonts.

---

## 5. Utility-first approach

Utility classes are small CSS classes that usually
control a single property or layout behavior.

Multiple classes can be combined directly in HTML.

### Example

```html
<div class="flex flex-col gap-4 p-4 bk-white rounded">
    <h2 class="text-xl font-bold">Title</h2>
    <p class="text-muted">Description</p>
</div>
```

Note: use an available font size class such as `text-lg`
or `text-2xl`. The framework does not currently define
a `text-xl` utility.

Each class has a specific responsibility:

| Class | Purpose |
| --- | --- |
| `flex` | Enable Flexbox |
| `flex-col` | Arrange items vertically |
| `gap-4` | Add 16px between items |
| `p-4` | Add 16px of internal spacing |
| `bk-white` | Apply the surface background |
| `rounded` | Apply medium rounded corners |
| `font-bold` | Apply bold typography |
| `text-muted` | Apply the secondary text color |

This approach reduces the need to create new CSS
classes for every HTML element.

---

## 6. Layout utilities

File: `utilities/layout.css`

### 6.1. Display

| Class | CSS property |
| --- | --- |
| `block` | display: block |
| `inline-block` | display: inline-block |
| `flex` | display: flex |
| `inline-flex` | display: inline-flex |
| `grid` | display: grid |
| `hidden` | display: none |

### 6.2. Flexbox

| Class | Purpose |
| --- | --- |
| `flex-row` | Row layout |
| `flex-col` | Column layout |
| `flex-1` | Grow and shrink within available space |
| `flex-wrap` | Allow items to wrap |
| `shrink-0` | Prevent an item from shrinking |

### 6.3. Alignment

| Class | Purpose |
| --- | --- |
| `items-start` | Cross-axis start |
| `items-center` | Cross-axis center |
| `items-end` | Cross-axis end |
| `justify-start` | Main-axis start |
| `justify-center` | Main-axis center |
| `justify-end` | Main-axis end |
| `justify-between` | Space between items |
| `justify-around` | Space around items |

Remember:

- `justify-*` controls the main axis.
- `items-*` controls the cross axis.
- The axes depend on the flex direction.

### Horizontal layout

```html
<div class="flex items-center justify-between gap-4">
    <span>My projects</span>
    <button class="btn btn-primary">Add project</button>
</div>
```

### Vertical layout

```html
<div class="flex flex-col gap-4">
    <h2>Title</h2>
    <p>Description</p>
    <button class="btn btn-primary">Continue</button>
</div>
```

### 6.4. Grid

| Class | Purpose |
| --- | --- |
| `grid-cols-1` | One column |
| `grid-cols-2` | Two equal columns |
| `grid-cols-3` | Three equal columns |
| `grid-cols-4` | Four equal columns |

Always combine these classes with `grid`.

```html
<div class="grid grid-cols-3 gap-4">
    <div>Project 1</div>
    <div>Project 2</div>
    <div>Project 3</div>
</div>
```

### 6.5. Dimensions

| Class | Purpose |
| --- | --- |
| `w-full` | Width: 100% |
| `w-half` | Width: 50% |
| `w-auto` | Automatic width |
| `w-fit` | Fit content width |
| `w-1` to `w-8` | Width based on spacing tokens |
| `h-full` | Height: 100% |
| `h-screen` | Height: 100vh |
| `min-h-screen` | Minimum height: 100vh |
| `h-1` to `h-8` | Height based on spacing tokens |
| `size-1` to `size-8` | Equal width and height |

Example: a 24px icon.

```html
<div class="size-5 shrink-0">
    <img src="icon.svg" alt="">
</div>
```

### 6.6. Positioning

Available classes:

- `relative`
- `absolute`
- `fixed`
- `sticky`
- `top-0`
- `bottom-0`
- `left-0`
- `right-0`

### 6.7. Images

| Class | Purpose |
| --- | --- |
| `object-cover` | Fill the container, allowing cropping |
| `object-contain` | Display the entire image |

---

## 7. Spacing utilities

File: `utilities/spacing.css`

### Padding

Padding creates space inside an element.

| Classes | Purpose |
| --- | --- |
| `p-1` to `p-8` | Padding on all sides |
| `px-4`, `px-6`, `px-7`, `px-8` | Horizontal padding |
| `py-2`, `py-3`, `py-4`, `py-6`, `py-7`, `py-8` | Vertical padding |

### Margin

Margin creates space outside an element.

| Class | Purpose |
| --- | --- |
| `m-4` | Margin on all sides |
| `mt-4` | Top margin: 16px |
| `mt-8` | Top margin: 64px |
| `mb-4` | Bottom margin: 16px |
| `m-auto` | Automatic margins |
| `mx-auto` | Automatic horizontal margins |
| `my-auto` | Automatic vertical margins |

### Gap

Gap creates space between Flexbox or Grid items.

Available classes: `gap-1` to `gap-8`.

```html
<div class="flex flex-col p-4 gap-3">
    <div>First item</div>
    <div>Second item</div>
</div>
```

In this example:

- The container has 16px of padding.
- The items are separated by 12px.

---

## 8. Color utilities

File: `utilities/colors.css`

### Background colors

| Class | Design token |
| --- | --- |
| `bk-primary` | --color-primary |
| `bk-secondary` | --color-secondary |
| `bk-gray` | --color-background |
| `bk-white` | --color-surface |
| `bk-border` | --color-border |
| `bk-success` | --color-success |
| `bk-danger` | --color-danger |
| `bk-warning` | --color-warning |
| `bk-gradient-brand` | --gradient-brand |

### Text colors

Available classes:

- `text-primary`
- `text-secondary`
- `text-default`
- `text-muted`
- `text-white`
- `text-success`
- `text-danger`
- `text-warning`

Example:

```html
<p class="text-success">
    Project submitted successfully.
</p>

<p class="text-danger">
    An error occurred.
</p>
```

---

## 9. Typography utilities

File: `base/typography.css`

### Font sizes

| Class | Size |
| --- | --- |
| `text-4xl` | 40px |
| `text-3xl` | 32px |
| `text-2xl` | 24px |
| `text-lg` | 18px |
| `text-base` | 16px |
| `text-sm` | 14px |
| `text-xs` | 12px |

Pixel equivalents assume a root font size of 16px.

### Font weights

| Class | Weight |
| --- | --- |
| `font-normal` | 400 |
| `font-medium` | 500 |
| `font-semibold` | 600 |
| `font-bold` | 700 |

### Text alignment

- `text-left`
- `text-center`
- `text-right`

### Line height and decoration

- `leading-tight`
- `leading-normal`
- `underline`

Example:

```html
<h1 class="text-3xl font-bold leading-tight">
    My dashboard
</h1>

<p class="text-sm text-muted">
    Manage your projects and skills.
</p>
```

---

## 10. Visual effects

File: `utilities/effects.css`

### Borders

- `border`
- `border-0`
- `border-primary`
- `border-danger`

### Border radius

- `rounded-sm`
- `rounded`
- `rounded-lg`
- `rounded-t-lg`
- `rounded-full`

### Other effects

- `shadow-md`
- `overflow-hidden`
- `overflow-auto`
- `cursor-pointer`

Example:

```html
<div class="bk-white border rounded-lg shadow-md p-4">
    Card content
</div>
```

---

## 11. Reusable components

Components combine multiple CSS properties into
a reusable interface element.

Unlike utilities, components usually represent
a complete UI element.

### 11.1. Buttons

File: `components/buttons.css`

Always use the base `btn` class with a button variant.

| Class | Purpose |
| --- | --- |
| `btn` | Base button |
| `btn-primary` | Main action |
| `btn-secondary` | Secondary action |
| `btn-danger` | Destructive action |
| `btn-ghost` | Low-emphasis action |
| `btn-sm` | Small button modifier |
| `btn-icon` | Standalone icon button |

```html
<button type="button" class="btn btn-primary">
    Save
</button>

<button type="button" class="btn btn-secondary">
    Cancel
</button>

<button type="button" class="btn btn-danger">
    Delete
</button>

<button type="button" class="btn btn-ghost">
    Learn more
</button>
```

Full-width button:

```html
<button type="submit" class="btn btn-primary w-full">
    Submit
</button>
```

Disabled button:

```html
<button type="button" class="btn btn-primary" disabled>
    Unavailable
</button>
```

Icon button:

```html
<button type="button" class="btn-icon" aria-label="Edit">
    <span class="size-5">
        <img src="edit.svg" alt="">
    </span>
</button>
```

### 11.2. Forms

File: `components/forms.css`

| Class | Purpose |
| --- | --- |
| `form-group` | Group a label and an input |
| `form-label` | Label typography |
| `form-input` | Standard input |
| `form-input-error` | Standard input error state |
| `form-error` | Validation error message |
| `input-group` | Input container with icons |
| `input-group-error` | Grouped input error state |
| `form-checkbox` | Native checkbox styling |

Standard input:

```html
<div class="form-group">
    <label for="email" class="form-label">
        Email address
    </label>

    <input
        type="email"
        id="email"
        name="email"
        class="form-input"
        required
    >
</div>
```

Input with an icon:

```html
<div class="form-group">
    <label for="email" class="form-label">
        Email address
    </label>

    <div class="input-group">
        <div class="size-5 shrink-0">
            <img src="email.svg" alt="">
        </div>

        <input
            type="email"
            id="email"
            name="email"
            class="form-input"
            required
        >
    </div>
</div>
```

Validation error:

```html
<div class="form-group">
    <label for="email" class="form-label">
        Email address
    </label>

    <input
        type="email"
        id="email"
        name="email"
        class="form-input form-input-error"
        aria-invalid="true"
        aria-describedby="email-error"
    >

    <p id="email-error" class="form-error">
        Please enter a valid email address.
    </p>
</div>
```

For inputs inside an `input-group`, apply
`input-group-error` to the outer container.

CSS only controls the visual appearance.

Validation and authentication logic must be handled
using HTML, TypeScript and the backend.

### 11.3. Dividers

File: `components/dividers.css`

Simple horizontal divider:

```html
<div class="divider"></div>
```

Divider with text:

```html
<div class="divider-text">
    <div class="divider"></div>
    <span>or</span>
    <div class="divider"></div>
</div>
```

---

## 12. Responsive design

File: `utilities/responsive.css`

Responsive utilities follow a mobile-first approach.

| Prefix | Minimum width |
| --- | --- |
| No prefix | All screen sizes |
| `md:` | 768px |
| `lg:` | 1024px |

### Available responsive utilities

Medium breakpoint:

- `md:hidden`
- `md:block`
- `md:flex`
- `md:flex-row`
- `md:flex-col`
- `md:w-half`
- `md:text-left`

Large breakpoint:

- `lg:hidden`
- `lg:block`
- `lg:flex`
- `lg:flex-row`
- `lg:flex-col`

### Responsive layout

```html
<div class="flex flex-col md:flex-row gap-4">
    <div class="w-full md:w-half">
        First section
    </div>

    <div class="w-full md:w-half">
        Second section
    </div>
</div>
```

The sections are displayed vertically on mobile
and horizontally from 768px.

### Responsive visibility

Desktop or tablet content:

```html
<div class="hidden md:block">
    Desktop content
</div>
```

Mobile-only content:

```html
<div class="block md:hidden">
    Mobile content
</div>
```

### Creating responsive utilities

Escape the colon in CSS selectors.

```css
@media (min-width: 768px) {
    .md\:block {
        display: block;
    }
}
```

Do not escape the colon in HTML.

```html
<div class="md:block"></div>
```

Only responsive classes defined in `responsive.css`
are available.

Unlike Tailwind CSS, this framework does not
automatically generate utility classes.

---

## 13. Light and dark themes

Theme variables are defined in `base/variables.css`.

The default theme is light.

To activate the dark theme, add `theme-dark`
to the root HTML element.

```html
<html lang="fr" class="theme-dark">
```

To return to the light theme, remove the class.

Components using theme-aware CSS variables
automatically receive the updated values.

For example, `bk-white` uses `--color-surface`
and therefore changes in dark mode.

Fixed colors such as `text-white` remain unchanged.

The current dark theme is a foundation.
Full dark theme compatibility must still be tested.

---

## 14. Building a new page

Before creating a new stylesheet, check whether
the required styles already exist in the framework.

### Step 1 — Import the framework

Import `main.css` using the correct relative path.

### Step 2 — Create the page structure

Use semantic HTML elements such as:

- header
- main
- section
- article
- nav
- aside
- footer

### Step 3 — Build the layout

Use existing Flexbox, Grid and spacing utilities.

### Step 4 — Add reusable components

Use existing buttons, forms and dividers.

### Step 5 — Apply the visual identity

Use typography, colors and effect utilities.

### Step 6 — Add page-specific styles if necessary

Create a stylesheet inside `styles/pages/` only
when existing utilities and components are not enough.

### Complete example

```html
<main class="min-h-screen bk-gray p-4">

    <section class="flex flex-col gap-4">

        <header class="flex items-center justify-between">
            <h1 class="text-3xl font-bold">
                My projects
            </h1>

            <button type="button" class="btn btn-primary">
                Add project
            </button>
        </header>

        <article class="bk-white border rounded-lg p-4">

            <div class="flex flex-col gap-3">

                <h2 class="text-lg font-semibold">
                    IntraVerse
                </h2>

                <p class="text-sm text-muted">
                    Student management platform.
                </p>

                <div class="divider"></div>

                <div class="flex items-center justify-between">

                    <span class="text-sm text-success">
                        In progress
                    </span>

                    <button
                        type="button"
                        class="btn btn-secondary btn-sm"
                    >
                        View project
                    </button>

                </div>

            </div>

        </article>

    </section>

</main>
```

This example uses only existing framework classes.

---

## 15. Extending the framework

The framework is designed to evolve with the project.

Before adding a new CSS class, determine where
it belongs.

| Requirement | Location |
| --- | --- |
| New shared color or spacing value | base/variables.css |
| New typography utility | base/typography.css |
| New layout utility | utilities/layout.css |
| New spacing utility | utilities/spacing.css |
| New visual effect | utilities/effects.css |
| New responsive utility | utilities/responsive.css |
| New reusable component | components/ |
| Page-specific layout | pages/ |

### Adding a utility

For example, if a new margin utility is required,
add it to `utilities/spacing.css`.

```css
/* Add top margin using the shared spacing scale. */
.mt-2 {
    margin-top: var(--space-2);
}
```

This is an example of a possible extension.
The class is not currently part of the framework.

### Adding a component

If a component is reused across multiple pages,
create a dedicated stylesheet inside `components/`.

Example:

```text
components/
└── cards.css
```

Then import it in `main.css`.

```css
@import url("./components/cards.css");
```

Add the import inside the Components section.

---

## 16. Naming conventions

Use lowercase class names and kebab-case.

Examples:

```css
.form-group {}
.btn-primary {}
.login-content {}
```

Naming patterns:

| Pattern | Purpose |
| --- | --- |
| `bk-*` | Background colors |
| `text-*` | Text styles and colors |
| `font-*` | Font weights |
| `p-*` | Padding |
| `m-*` | Margin |
| `gap-*` | Layout spacing |
| `w-*` | Width |
| `h-*` | Height |
| `size-*` | Square dimensions |
| `btn-*` | Button components |
| `form-*` | Form components |
| `md:*` | Medium breakpoint |
| `lg:*` | Large breakpoint |

Page-specific classes should use a meaningful prefix.

Examples:

- `login-content`
- `dashboard-header`
- `projects-list`

---

## 17. Best practices

- Reuse existing utility classes.
- Reuse existing components.
- Use design tokens instead of hardcoded values.
- Keep shared and page-specific styles separate.
- Avoid duplicate CSS declarations.
- Avoid unnecessary use of `!important`.
- Use semantic HTML.
- Associate form labels with their inputs.
- Provide accessible names for icon buttons.
- Test layouts on mobile, tablet and desktop.
- Check keyboard navigation and focus states.
- Write meaningful comments in English.
- Update this README when adding new shared styles.

---

## 18. Reference implementation

The login page is the first implementation
of the custom CSS framework.

It demonstrates:

- Responsive layouts.
- Flexbox utilities.
- Shared design tokens.
- Button components.
- Form components.
- Divider components.
- Typography utilities.
- Page-specific styles.
- Accessible form labels.

Use the login page as a reference when developing
new IntraVerse pages.

---

## 19. Project status

This framework is currently under development.

New utilities and reusable components will be added
as the application grows.

The objective is not to reproduce the entire
Tailwind CSS framework, but to build a lightweight
and maintainable CSS framework adapted to the
specific needs of IntraVerse.
