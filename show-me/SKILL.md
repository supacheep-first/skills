---
name: show-me
description: Re-say the current topic as the smallest picture that answers it — a code-shape sketch, an svg diagram, or one focused artifact.
argument-hint: "[topic, file, or branch] — empty means your last answer"
disable-model-invocation: true
---

The topic is the arguments when given; otherwise it is the point the conversation is on, usually your last answer, re-said visually.

Pick the **smallest view** that answers the question, and stop once it is answered: one view is the norm, a few when the question truly has several parts. Each view sits directly under the one or two sentences it backs, and the reply opens on the first of those sentences. Keep only the calls, files, props, state and boundaries the current question needs; a true detail that answers nothing gets cut.

Draw from the code as it stands: read the names you show (functions, files, components) rather than recalling them. For a branch or merge request, take the file list first (`git diff --stat`), then read the hunks behind every part you draw, and show what changed as a diff of the views below, not the raw diff.

## Views

- **Pseudocode** for logic or an algorithm:
  ```text
  on(resetPassword)
    if token expired
      reject "link expired"
    hash new password
    revoke other sessions
  ```
- **Call tree** for runtime control flow inside the code, indented by depth:
  ```text
  handleCheckout
    validateCart
    reserveStock
      lockRows
    chargeCard
  ```
- **Component tree** for UI structure, with the state and module boundaries that matter:
  ```text
  <OrderPage> (app/orders/page.tsx)
    useOrderQuery()
    <OrderSummary>
      <PriceRow> (shared/ui)
  ```
- **File tree**, shallow, one line of responsibility per file, for ownership or a broad refactor:
  ```text
  billing/
  ├── invoice.ts   # builds the invoice from an order
  ├── tax.ts       # rate lookup per region
  └── gateway/     # talks to the payment provider
  ```
- **Signatures** for new functions, contracts or types: the declarations alone (name, parameters and return; fields for a type), no bodies:
  ```text
  applyCoupon(cart: Cart, code: string): Cart
  type Coupon = { code: string; percentOff: number; expiresAt: Date }
  ```
- **Diff** of any view above, when the point is what changes and the rest already exists: unchanged lines for context, `+` added, `-` removed.
  ```diff
   handleCheckout
     validateCart
  +  applyCoupon
     reserveStock
       lockRows
  -  chargeCard
  +  enqueueCharge
  ```
- **Full block** of code when most of it is new, when cutting lines would hide who owns what or in what order, or when the user needs a target to copy.
- **Diagram** for interaction or data flow across parts (services, processes, people): a fenced code block tagged `svg`, which the terminal draws as a picture, in the `butter|green` theme `~/.claude/CLAUDE.md` sets for artifacts.
- **Artifact** for a screen, a layout, states side by side, or anything too dense for one svg: one focused page (a diagram, an infographic, or a few slides) with the real labels and data, published with the Artifact tool and designed through the `artifact-design` skill.
