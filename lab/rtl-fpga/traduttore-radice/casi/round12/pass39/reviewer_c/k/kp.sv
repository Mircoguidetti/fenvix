package kp; typedef enum logic [1:0] {ADD,SUB,MIN,OP_BAD} op_e; typedef struct packed {logic [3:0] id; op_e op; logic [31:0] a,b;} req_t; typedef struct packed {logic [3:0] id; logic [31:0] d; logic z;} rsp_t;
 function automatic logic [31:0] alu(op_e o, logic [31:0] a,b); unique case (o) ADD: alu=a+b; SUB: alu=a-b; MIN: alu=a<b?a:b; default: alu='0; endcase endfunction endpackage
