---
type: Query
soul.Query.id: <soul/Query/soul-kit-recent>
soul.Query.title: "What changed lately"
soul.Query.description: "Current documents ordered by their last change (updatedDate), newest first."
soul.Query.cue:
  - "Looking up which soul documents were most recently modified"
soul.Query.kitManaged: true
soul.Query.service: "git-lex"
---

# What changed lately

> **Delivered by the soul kit.** `git lex kit-update` replaces this file, so do not
> edit it. To change it, copy it to a new name of your own.

Documents in the live `NamedGraph/now` view ordered by their last change,
newest first. git-lex works out `updatedDate` from the commit history each time
it syncs: the last commit that changed the document, not counting mechanical
commits (`git lex save --mechanical`).

```sparql
SELECT ?doc ?date
WHERE {
  GRAPH <git-lex/NamedGraph/now> {
    ?doc <https://repolex.ai/ontology/git-lex/updatedDate> ?date
  }
}
ORDER BY DESC(?date)
LIMIT 20
```
