parser grammar RxyLangParser;

options { tokenVocab = RxyLangLexer; }

// Program [entry]

program
    : moduleStatement topLevelStatements
    ;

topLevelStatements
    : topLevelStatement*
    ;

topLevelStatement
    : structStatement
    | functionStatement
    | variableStatement
    | importStatement
    | typedefStatement
    | interfaceStatement
    | enumStatement
    | classStatement
    | unionStatement
    ;

// Statements [containers]

statements
    : statement*
    ;

statement
    : structStatement
    | unionStatement
    | interfaceStatement
    | expressionStatement
    | variableStatement
    | functionStatement
    | returnStatement
    | typedefStatement
    | enumStatement
    | classStatement
    | ifStatement
    | forStatement
    | whileStatement
    | tryStatement
    | lockStatement
    | continueStatement
    | breakStatement
    | deleteStatement
    // | gotoStatement
    | throwStatement
    | nopStatement
    | discardStatement
    | matchStatement
    | doStatement
    | repeatStatement
    ;

// Statements [bodies]

body
    : LBRACK statements RBRACK
    | EQARROW expression
    | COLON statement
    ;

bBody
    : b=body
      ( {$b.ctx.EQARROW() != None}? SEMICOLON
      | {$b.ctx.EQARROW() == None}?
      )
    ;

// Statements [module & imports]

moduleStatement
    : MODULE identifier (DOT identifier)* SEMICOLON
    ;

importStatement
    : IMPORT importExpression SEMICOLON
    ;

importExpression
    : importExpression DOT importExpression
    | importExpression DOT LBRACK importExpression (COMMA importExpression)* RBRACK
    | identifier (AS identifier)?
    ;

// Statements [control flow]

expressionStatement
    : expression SEMICOLON
    ;

returnStatement
    : RETURN ((AT | HASH) LPAREN expression RPAREN)? expression? SEMICOLON
    ;

breakStatement
    : BREAK SEMICOLON
    ;

continueStatement
    : CONTINUE SEMICOLON
    ;

ifStatement
    : IF (ifCheckAssign | expression) bBody (ELSE (ifStatement | bBody))?
    ;

ifCheckAssign
    : identifier ASSIGN caseValueEnum
    ;

whileStatement
    : WHILE expression bBody
    ;

doStatement
    : DO bBody WHILE expression SEMICOLON
    ;

forStatement
    : FOR forHeader bBody
    ;

forHeader
    : identifier (COLON type)? IN expression
    | (identifier variableValueType)? SEMICOLON expression? SEMICOLON expression?
    ;

gotoStatement
    : GOTO identifier SEMICOLON
    ;

throwStatement
    : THROW expression SEMICOLON
    ;

tryStatement
    : TRY bBody catchStatement+ finallyStatement?
    ;

catchStatement
    : CATCH (identifier COLON type)? bBody
    ;

finallyStatement
    : FINALLY bBody
    ;

lockStatement
    : LOCK UNTIL? expression bBody (ELSE bBody)?
    ;

deleteStatement
    : DELETE accessIdentifier SEMICOLON
    ;

nopStatement
    : NOP SEMICOLON
    ;

matchStatement
    : MATCH expression LBRACK matchBody RBRACK
    ;

repeatStatement
    : REPEAT bBody UNTIL expression SEMICOLON
    ;

matchBody
    : casePart*
    ;

casePart
    : CASE expression (COMMA expression)* bBody
    | CASE identifier bBody
    | CASE caseValueEnum bBody
    | DEFAULT bBody
    ;

caseValueEnum
    : accessIdentifier LPAREN identifier (COMMA identifier)* RPAREN
    | accessIdentifier LBRACK identifier (COMMA identifier)* RBRACK
    ;

discardStatement
    : UNDERSCORE ASSIGN (bBody | expression SEMICOLON)
    ; 

// Declarations [variables]

variableStatement
    : visibilityModifier? modifiers? identifier variableValueType SEMICOLON
    ;

variableValueType
    : COLON type (ASSIGN expression)?
    | ASSIGNTYPE expression
    ;

// Declarations [type aliases]

typedefStatement
    : (STRICT | INTER)? TYPE identifier ASSIGN type SEMICOLON
    ;

// Declarations [functions]

functionHeader
    : visibilityModifier? CONST? functionHeaderModifier? ASYNC? FN identifier genericIdentifier? LPAREN paramList? UNPACK? RPAREN type? throwsPart?
    ;

functionHeaderModifier
    : ABSTRACT
    | VIRTUAL
    | OVERRIDE
    | PREDICATE LT (type | accessIdentifier) GT
    | STATIC
    ;


functionStatement
    : functionHeader (bBody | SEMICOLON)
    ;

throwsPart
    : THROWS type
    | THROWS LBRACE type (COMMA type)* RBRACE
    ;

paramList
    : paramPart (COMMA paramPart)*
    ;

paramPart
    : (MOVE | COPY | ref)? identifier COLON type (ASSIGN expression)?
    ;

anonymousParamList
    : anonymousParamPart (COMMA anonymousParamPart)*
    ;

anonymousParamPart
    : (MOVE | COPY | ref)? (IDENTIFIER COLON)? type
    ;

// Declarations [generics]

genericIdentifier
    : LT genericPart (COMMA genericPart)* GT
    ;

genericPart
    : genericPartType IDENTIFIER ((ASSIGN | IS) genericPartClauses)?
    ;

genericPartType
    : TYPE
    | type
    ;

genericPartClauses
    : LBRACE orClause RBRACE
    | genericPartClause
    ;

orClause
    : andClause (OR andClause)*
    ;

andClause
    : genericPartClauses (AND genericPartClauses)*
    ;
    
genericPartClause
    : type
    | ARROW type
    | accessIdentifier LPAREN argList? RPAREN
    ;

genericTypeIdentifier
    : LT type (COMMA type)* GT
    ;

// Declarations [structs]

structStatement
    : basicModifiers STRUCT identifier? genericIdentifier? LBRACK structBody RBRACK
    ;

structBody
    : structBodyElement*
    ;

structBodyElement
    : fieldVarProperty
    | fieldFieldProperty
    | functionStatement
    ;

// Declarations [union]

unionStatement
    : basicModifiers UNION identifier? genericIdentifier? LBRACK structBody RBRACK
    ;

// Declarations [classes]

classStatement
    : visibilityModifier? classModifiers? CLASS identifier genericIdentifier? inheritencePart? LBRACK classBody RBRACK
    ;

classModifiers
    : classModifier+
    ;

classModifier
    : PARTIAL
    | SEALED
    ;

inheritencePart
    : COLON visibilityModifier type (COMMA visibilityModifier type)* implementsPart?
    ;

implementsPart
    : IMPLEMENTS type
    | IMPLEMENTS LBRACE type (COMMA type)* RBRACE
    ;
    
classBody
    : classBodyElement*
    ;

classBodyElement
    : fieldVarProperty
    | fieldFieldProperty
    | functionStatement
    | constructorDestructor
    | structStatement
    | classStatement
    | interfaceStatement
    | unionStatement
    | enumStatement
    ;

constructorDestructor
    : visibilityModifier? BITNOT? THIS LPAREN paramList? RPAREN throwsPart? bBody
    ;

// Declarations [interfaces]

interfaceStatement
    : basicModifiers INTERFACE identifier? genericIdentifier? LBRACK interfaceBody RBRACK
    ;

interfaceBody
    : (functionHeader SEMICOLON)*
    ;

// Declarations [enums]

enumStatement
    : basicModifiers ENUM identifier (COLON type)? LBRACK enumBody RBRACK
    ;

enumBody
    : enumBodyPart (COMMA enumBodyPart)*
    ;

enumBodyPart
    : identifier (ASSIGN expression)?
    | identifier LBRACK structBody RBRACK
    | identifier LPAREN anonymousParamList? RPAREN
    ;

// Declarations [fields & properties]

fieldVarProperty
    : visibilityModifier? modifiers? identifier variableValueType SEMICOLON
    ;

fieldFieldProperty
    : visibilityModifier? modifiers? identifier COLON type fieldFieldProperties (ASSIGN expression)? SEMICOLON
    ;

fieldFieldProperties
    : fieldFieldPropertyPart*
    ;

fieldFieldPropertyPart
    : GET SEMICOLON
    | GET bBody
    | SET (LT type GT)? SEMICOLON
    | SET (LT type GT)? bBody
    ;

// Modifiers [visibility]

visibilityModifier
    : PUBLIC     // fucking public what you think?
    | PRIVATE    // current file / class 
    | PROTECTED  // subclasses
    | FILE       // current file
    | INTERNAL   // local to project
    | MODULE     // local to current module
    ;

// Modifiers [declaration]

basicModifiers
    : basicModifier*
    ;

basicModifier
    : (INTER | STRICT)
    | visibilityModifier
    ;

// Modifiers [storage]

modifiers
    : modifier+
    ;

modifier
    : STATIC
    | CONST
    | VOLATILE
    | ASYNC
    ;

// Identifiers [names & contextual keywords]

identifier
    : PTR | REF | TYPE | FILE | DEFAULT | SIZED | GET | SET | IN
    | IDENTIFIER
    ;

accessIdentifier
    : identifier (DOT identifier)*
    ;

// Types [core]

type
    : structStatement QMARK?
    | unionStatement QMARK? 
    | interfaceStatement QMARK?
    | enumStatement QMARK?
    | accessIdentifier genericTypeIdentifier? QMARK?
    | pointerType QMARK?
    | functionType QMARK?
    | type LBRACE expression RBRACE QMARK?
    | sizedType
    ;

sizedType
    : SIZED LT (SIGNED | UNSIGNED | FLOATING) COMMA (NUMBER | STUPID) GT
    ;

sizedTyped
    : SIGNED
    | UNSIGNED
    | FLOATING
    ;


// Types [pointers & references]

pointerType
    : CONST type
    | ptr ARROW type
    | ref ARROW type
    | WEAK type
    ;

ref
    : WEAK? REF
    ;

ptr
    : WEAK? PTR
    ;

// Types [functions]

functionType
    : ASYNC? FN LPAREN anonymousParamList? RPAREN type?
    ;

// Expressions [entry]

expression
    : assignmentExpression
    ;

// Expressions [logical]

assignmentExpression
    : matchExpression (ASSIGN | PLUSEQ | MINUSEQ | MULEQ | DIVEQ | MODEQ | ANDEQ | OREQ | XOREQ | LEFTEQ | RIGHTEQ) assignmentExpression
    | matchExpression
    ;

matchExpression
    : matchExpression MATCH LBRACK matchBody RBRACK
    | ternary
    ;

ternary
    : orComparison QMARK expression COLON expression
    | orComparison
    ;

orComparison
    : orComparison OR andComparison
    | andComparison
    ;

andComparison
    : andComparison AND equalityComparison
    | equalityComparison
    ;


// Expressions [comparison]

equalityComparison
    : equalityComparison (EQ | NEQ) greatComparison
    | greatComparison
    ;

isComparison    
    : isComparison IS type identifier?
    | greatComparison
    ;

greatComparison
    : greatComparison (GT | LT | GEQ | LEQ) bitwiseExpressionFart
    | bitwiseExpressionFart
    ;
 

// Expressions [arithmetic & bitwise]

additionSubtractionExpression
    : additionSubtractionExpression (PLUS | MINUS) multiplicationDivisionExpression
    | multiplicationDivisionExpression
    ;

bitwiseExpressionFart
    : bitwiseExpressionFart BITOR bitwiseExpressionPoop
    | bitwiseExpressionPoop
    ;

bitwiseExpressionPoop
    : bitwiseExpressionPoop BITXOR bitwiseExpressionShit
    | bitwiseExpressionShit
    ;

bitwiseExpressionShit
    : bitwiseExpressionShit BITAND bitshiftExpression
    | bitshiftExpression
    ;

bitshiftExpression
    : bitshiftExpression shiftExpression additionSubtractionExpression
    | additionSubtractionExpression
    ;

shiftExpression
    : a=LT b=LT {$a.index + 1 == $b.index}? // << 
    | a=GT b=GT {$a.index + 1 == $b.index}? // >>
    ;

multiplicationDivisionExpression
    : multiplicationDivisionExpression (STAR | DIVISION | MODULO) coalessenceExpression
    | coalessenceExpression
    ;

coalessenceExpression
    : coalessenceExpression COALESCE asExpression
    | asExpression
    ;

// Expressions [as]
asExpression
    : unaryExpression ARROW (STATIC | DYNAMIC | REINTERPRET)? type
    | unaryExpression
    ;

// Expressions [calls & member access]

awaitExpression
    : AWAIT awaitExpression
    | callExpression
    ;

callExpression
    : callExpression LPAREN argList? RPAREN lambdaExpression?
    | callExpression (QMARK | NOT)? DOT identifier
    | callExpression lambdaExpression
    | callExpression (INCREMENT | DECREMENT)
    | callExpression LBRACE sliceExpression RBRACE
    | callExpression genericTypeIdentifier
    | atom
    ;

sliceExpression
    : expression (COLON expression)? (COLON expression)?
    ;

argList
    : expression (COMMA expression)*
    ;

// Expressions [casts & unary]

castExpression
    : (STATIC | DYNAMIC | REINTERPRET)? LPAREN type RPAREN unaryExpression
    ;

unaryExpression
    : ( NOT | BITAND | BITNOT | STAR | INCREMENT | DECREMENT | MINUS | PLUS | ref | COPY | MOVE | UNPACK) unaryExpression
    | castExpression
    | SIZEOF (unaryExpression | type)
    | TYPEOF unaryExpression
    | OFFSETOF unaryExpression
    | ADDRESS unaryExpression
    | awaitExpression
    ;


// Expressions [atoms]

atom
    : STRING
    | THIS
    | BASE
    | identifier
    | NUMBER
    | HEX_LITERAL
    | BINARY
    | CHARACTER
    | LPAREN expression RPAREN
    | expressionBlock
    | creationExpression
    | lambdaExpression
    | listExpression
    | listRangeExpression
    ;

listExpression
    : LBRACE expression (COMMA expression)* RBRACE
    ;

listRangeExpression 
    : LBRACE expression (COLON expression)? (COLON expression)? RBRACE
    ;

expressionBlock
    : ASYNC? LBRACK statement+ RBRACK
    ;

// Expressions [creation]

creationExpression
    : (NEW (LPAREN accessIdentifier RPAREN)? | UNIQUE (LPAREN identifier RPAREN)? | SHARED | STACK) accessIdentifier (structStyleCreation | classStyleCreation)?
    | accessIdentifier? structStyleCreation
    ;

structStyleCreation
    : LBRACK structStyleCreationArguments? RBRACK
    ;

structStyleCreationArguments
    : argList
    | fieldOrdering
    ;

fieldOrdering
    : fieldPart (COMMA fieldPart)*
    ;

fieldPart
    : identifier COLON expression
    ;

classStyleCreation
    : LPAREN argList? RPAREN
    ;

// Expressions [lambdas]

lambdaExpression
    : ASYNC? FN lambdaHeader body
    ;

lambdaHeader
    : (LPAREN paramList? RPAREN)? (LBRACE lambdaCaptureList? RBRACE)?
    ;

lambdaCaptureList
    : lambdaCapture (COMMA lambdaCapture)*
    ;

lambdaCapture
    : (MOVE | COPY | ref)? expression
    ;

// Operator

operator
    : PLUS
    | MINUS
    | STAR
    | DIVISION
    | MODULO
    | EQ
    | NEQ
    ;