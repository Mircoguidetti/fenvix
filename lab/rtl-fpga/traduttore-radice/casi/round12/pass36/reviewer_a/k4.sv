// hierarchical register: parts of a struct by several always, bind-like generate if, param override through defparam, tasks
module k4(input logic clk, rst, input logic [31:0] cfg, input logic [2:0] we, output logic [31:0] st, output logic [3:0] fl);
 typedef struct packed {logic [7:0] a; logic [15:0] b; logic [7:0] c;} r_t; r_t r; always_ff @(posedge clk) if (rst) r.a<=8'h11; else if (we[0]) r.a<=cfg[31:24]; always_ff @(posedge clk) if (rst) r.b<=0; else if (we[1]) r.b<=r.b+cfg[23:8]; always_ff @(posedge clk) begin if (we[2]) r.c<=cfg[7:0]; if (rst) r.c<=8'hff; end
 task automatic upd(input logic [3:0] x, inout logic [3:0] y); y = y ^ x; if (x[0]) y = y + 1; endtask
 always_ff @(posedge clk) begin logic [3:0] t; t = fl; for (int i=0;i<4;i++) upd(r.b[i*4+:4], t); fl <= rst ? '0 : t; end assign st = {r.c, r.b, r.a}; endmodule
