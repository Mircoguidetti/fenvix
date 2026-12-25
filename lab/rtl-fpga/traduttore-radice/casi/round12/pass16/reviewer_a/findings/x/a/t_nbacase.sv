typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_nbacase(input clk, input rst, a, output reg [1:0] st); reg [1:0] nx; always @(*) begin nx <= st; case (st) 0: if (a) nx <= 1; 1: nx <= 2; default: nx <= 0; endcase end always @(posedge clk) if (rst) st <= 0; else st <= nx; endmodule
