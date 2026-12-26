package cp; typedef struct packed {logic [3:0] lo; logic [3:0] hi; logic signed [3:0] s;} c_t; localparam c_t C='{lo:6,hi:12,s:-3}; localparam int LO=6; localparam int NEG=-1; endpackage
module t_ba(input clk, input [3:0] d, output logic [7:0] y1); always_ff @(posedge clk) y1[cp::LO +: 4]<=d; endmodule
module t_bb(input clk, input [3:0] d, output logic [7:0] y1); always_ff @(posedge clk) y1[cp::C.lo +: 4]<=d; endmodule
module t_bc(input clk, input [1:0] d, output logic [7:0] y1); always_ff @(posedge clk) y1[cp::NEG +: 2]<=d; endmodule
module t_bd(input clk, input [1:0] d, output logic [6:2] y1); always_ff @(posedge clk) y1[cp::C.lo-5 +: 2]<=d; endmodule
module t_be(input signed [3:0] a, output logic y1,e1); always_comb case(a) inside [cp::C.s:4'sd2]: y1=1; default: y1=0; endcase assign e1=a>=-3&&a<=2; endmodule
module t_bf(input [3:0] a, output logic [7:0] y1,e1); always_comb begin y1=0; repeat(cp::C.lo+cp::C.hi) y1+=a; e1=a*2; end endmodule
module t_bg(input [3:0] a, output logic [7:0] y1,e1); logic [7:0] m[4]; localparam cp::c_t K='{lo:3,hi:2,s:1}; always_comb begin m='{default:'0}; m[K.lo+K.hi]=a; y1=m[0]|m[1]|m[2]|m[3]; e1=0; end endmodule
module t_bh(input [2:0] a, output logic y1,e1); assign y1=a inside {[cp::C.lo:cp::C.hi]}; assign e1=a>=6; endmodule
