(lang dune 3.22)

(name hc_bug)

(generate_opam_files true)

(source
 (github 3ulalia/hc_bug))

(license MIT)

(package
 (name hc_bug)
 (synopsis "A short synopsis")
 (description "A longer description")
 (depends ocaml hardcaml hardcaml_circuits ppx_hardcaml ppx_jane))

; See the complete stanza docs at https://dune.readthedocs.io/en/stable/reference/dune-project/index.html
