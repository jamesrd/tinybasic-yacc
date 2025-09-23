typedef enum { typeCon, typeId, typeOpr, typeStr } nodeEnum;

/* constants */
typedef struct {
  int value; /* value of constant */
} conNodeType;

/* identifiers */
typedef struct {
  int i; /* subscript to sym array */
} idNodeType;

/* strings */
typedef struct {
  char *value;
} strNodeType;

/* operators */
typedef struct {
  int oper;                  /* operator */
  int nops;                  /* number of operands */
  struct nodeTypeTag *op[1]; /* operands, extended at runtime */
} oprNodeType;

typedef struct nodeTypeTag {
  nodeEnum type; /* type of node */

  union {
    conNodeType con; /* constants */
    idNodeType id;   /* identifiers */
    oprNodeType opr; /* operators */
    strNodeType str; /* strings */
  };
} nodeType;

typedef struct {
  int num;
  nodeType *node;
} line;

typedef struct lineList {
  line *line;
  struct lineList *next;
} lineList;

extern int sym[26];
extern int showWarnings;
