lexer grammar RxyLangLexer;

// Keywords [declarable types]
CLASS       : 'class';
STRUCT      : 'struct';
UNION       : 'union';
FN          : 'fn';
ENUM        : 'enum';
INTERFACE   : 'interface';

// Keywords [top level]
MODULE      : 'module';
IMPORT      : 'import';

// Keywords [visibility]
PUBLIC      : 'public';
PRIVATE     : 'private';
PROTECTED   : 'protected';
INTERNAL    : 'internal';
FILE        : 'file';

// Keywords [flow control]
IF          : 'if';
ELSE        : 'else';
FOR         : 'for';
WHILE       : 'while';
MATCH       : 'match';
CASE        : 'case';
CONTINUE    : 'continue';
BREAK       : 'break';
DO          : 'do';
LOCK        : 'lock';
GOTO        : 'goto';
TRY         : 'try';
CATCH       : 'catch';
FINALLY     : 'finally';
THROW       : 'throw';
RETURN      : 'return';
NOP         : 'nop';
REPEAT      : 'repeat';
UNTIL       : 'until';

// Keywords [modifiers]
STATIC      : 'static';
CONST       : 'const';
PARTIAL     : 'partial';
SEALED      : 'sealed';
ABSTRACT    : 'abstract';
STRICT      : 'strict';
INTER       : 'inter';
VOLATILE    : 'volatile';
VIRTUAL     : 'virtual';
THROWS      : 'throws';
WHERE       : 'where';
IMPLEMENTS  : 'implements';
GET         : 'get';
SET         : 'set';
WEAK        : 'weak';
OVERRIDE    : 'override';
PREDICATE   : 'predicate';


// Sized types
UNSIGNED    : 'unsigned';
SIGNED      : 'signed';
FLOATING    : 'floating';
STUPID      : 'stupid';

// Keywords [types]
TYPE        : 'type';
PTR         : 'ptr';
REF         : 'ref';
DEFAULT     : 'default';
SIZED       : 'sized';

// Keywords [async/await]
ASYNC       : 'async';
AWAIT       : 'await';

// Keywords [operators]
IN          : 'in';
AS          : 'as';
IS          : 'is';
SIZEOF      : 'sizeof';
TYPEOF      : 'typeof';
OFFSETOF    : 'offsetof';
ADDRESS     : 'addr';
THIS        : 'this';
BASE        : 'base';

// Keywords [cast types]
DYNAMIC     : 'dynamic';
REINTERPRET : 'reinterpret';

// Keywords [memory]
MOVE        : 'move';
COPY        : 'copy';
NEW         : 'new';
STACK       : 'stack';
UNIQUE      : 'unique';
SHARED      : 'shared';
DELETE      : 'delete';



// Tokens
DOT         : '.';
COMMA       : ',';
COLON       : ':';
SEMICOLON   : ';';
LBRACK      : '{';
RBRACK      : '}';
LBRACE      : '[';
RBRACE      : ']';
LPAREN      : '(';
RPAREN      : ')';
ASSIGN      : '=';
EQ          : '==';
ASSIGNTYPE  : ':=';
NEQ         : '!=';
GT          : '>';
LT          : '<';
GEQ         : '>=';
LEQ         : '<=';
EQARROW     : '=>';
NOT         : '!';
QMARK       : '?';
BITAND      : '&';
BITOR       : '|';
BITNOT      : '~';
BITXOR      : '^';
AND         : '&&';
OR          : '||';
ARROW       : '->';
AT          : '@';
HASH        : '#';
PLUSEQ      : '+=';
MINUSEQ     : '-=';
MULEQ       : '*=';
DIVEQ       : '/=';
MODEQ       : '%=';
ANDEQ       : '&=';
OREQ        : '|=';
XOREQ       : '^=';
LEFTEQ      : '<<=';
RIGHTEQ     : '>>=';

COALESCE    : '??';
UNPACK      : '..';

PLUS        : '+';
MINUS       : '-';
STAR        : '*';
DIVISION    : '/';
MODULO      : '%';

INCREMENT   : '++';
DECREMENT   : '--';

UNDERSCORE  : '_';


TRUE        : 'true';
FALSE       : 'false';
NULL        : 'null';

// String
fragment QUOTE_STAN  : '"';
fragment QUOTE_FORM  : 'f"';

fragment CHAR        : '\'';
fragment ESCAPE_SEQ  : '\\' ['"\\nrt0];

fragment HEX_DIGIT   : [0-9a-fA-F] ;

// Variable Tokens
IDENTIFIER  : [a-zA-Z_][a-zA-Z0-9_]* ;
NUMBER      : ([0-9][0-9_]*('.'[0-9_]+)?)|([0-9.][0-9_]+) ('f'|'u'|'l'|'i' [0-9]*);
HEX_LITERAL : '0' [xX] HEX_DIGIT+ ;
BINARY      : 'b'[01]+;
STRING      : (QUOTE_STAN | QUOTE_FORM) ~["\r\n]* QUOTE_STAN;
CHARACTER   : CHAR ( ESCAPE_SEQ | ~['\\\r\n] ) CHAR;

WS : [ \t\n\r] -> skip;

LINE_COMMENT : '//' ~[\r\n]* -> skip;

BLOCK_COMMENT : '/*' .*? '*/' -> skip ;