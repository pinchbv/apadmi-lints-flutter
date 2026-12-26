# image_network_needs_builders

Handle the loading and error states of `Image.network`.

## Details

Without a `loadingBuilder` and `errorBuilder`, users see nothing while an image loads, and a broken image when it fails. Test files are ignored.

**BAD:**

```dart
Image.network(url);
```

**GOOD:**

```dart
Image.network(
  url,
  loadingBuilder: (context, child, progress) => progress == null ? child : const Placeholder(),
  errorBuilder: (context, error, stackTrace) => const Icon(Icons.error),
);
```

## Usage

This rule is disabled by default. Enable it in the root `analysis_options.yaml`:

```yaml
plugins:
  apadmi_lints:
    version: ^3.1.0
    diagnostics:
      image_network_needs_builders: true
```

Suppress a single occurrence with an ignore comment:

```dart
// ignore: apadmi_lints/image_network_needs_builders
```
