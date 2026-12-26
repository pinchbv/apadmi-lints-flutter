# prefer_list_builder

Build the items of a dynamic list lazily.

## Details

`ListView(children: ...)` builds every item up front, even the ones off screen. The rule reports `ListView` and `GridView` when the number of children isn't fixed in the code, so short lists of literal children are allowed.

**BAD:**

```dart
ListView(children: [for (final item in items) ItemTile(item)]);
```

**GOOD:**

```dart
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => ItemTile(items[index]),
);
```

## Usage

This rule is disabled by default. Enable it in the root `analysis_options.yaml`:

```yaml
plugins:
  apadmi_lints:
    version: ^3.1.0
    diagnostics:
      prefer_list_builder: true
```

Suppress a single occurrence with an ignore comment:

```dart
// ignore: apadmi_lints/prefer_list_builder
```
