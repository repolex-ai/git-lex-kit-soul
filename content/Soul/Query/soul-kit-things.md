---
type: Query
soul.Query.id: <soul/Query/soul-kit-things>
soul.Query.title: "Everything in this repo, by class"
soul.Query.description: "Counts every distinct typed thing in the repository — documents, commits, files, facts of every class."
soul.Query.cue:
  - "Checking the overall shape and class counts of this soul repository"
soul.Query.kitManaged: true
soul.Query.service: "git-lex"
---

# Everything in this repo, by class

> **Delivered by the soul kit.** `git lex kit-update` replaces this file, so do not
> edit it. To change it, copy it to a new name of your own.

Counts every distinct typed thing in the repository's default view — live
documents, soul, foundation, and named graph descriptors. A quick shape check.

```sparql
SELECT ?class (COUNT(DISTINCT ?s) AS ?count)
WHERE { ?s a ?class }
GROUP BY ?class
ORDER BY DESC(?count)
```
