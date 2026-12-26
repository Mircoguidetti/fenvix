package cp; typedef struct packed {logic [3:0] lo; logic [3:0] hi;} c_t; localparam c_t C='{lo:1,hi:12}; localparam int LO=1; endpackage
module t_ca(input clk, input [4:0] a, input [1:0] d, output logic [6:2] y1,e1); always_ff @(posedge clk) begin y1<=a; y1[cp::C.lo +: 2]<=d; e1<={a[4:1],d[1]}; end endmodule
module t_cb(input clk, input [4:0] a, input [1:0] d, output logic [6:2] y1,e1); always_ff @(posedge clk) begin y1<=a; y1[cp::LO +: 2]<=d; e1<={a[4:1],d[1]}; end endmodule
module t_cc(input clk, input [4:0] a, input [1:0] d, output logic [6:2] y1,e1); always_ff @(posedge clk) begin y1<=a; y1[1 +: 2]<=d; e1<={a[4:1],d[1]}; end endmodule
