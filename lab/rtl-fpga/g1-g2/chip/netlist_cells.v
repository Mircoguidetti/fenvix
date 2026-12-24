// round 34 (MEDIUM): the cells of a netlist with escaped names that are not a plain instance array: two cells for the
// bits of one register, a name with and without an index, two indexes, a gap, a dot, different parameters
module nlc_dffr(input C, input R, input D, output reg Q); initial Q = 0; always @(posedge C) Q <= D & ~R; endmodule
module nlc_dffs(input C, input S, input D, output reg Q); initial Q = 0; always @(posedge C) Q <= D | S; endmodule
module nlc_dff #(parameter INIT = 1'b0)(input C, input D, output reg Q); initial Q = INIT; always @(posedge C) Q <= D; endmodule
module nlc(input clk, input rst, input d, output reg [8:0] q);
  wire a0, a1, a2, a3, a4, a5, a6, a7, a8;
  nlc_dffr \cnt_reg[0] (.C(clk), .R(rst), .D(d), .Q(a0));
  nlc_dffs \cnt_reg[1] (.C(clk), .S(rst), .D(a0), .Q(a1));
  nlc_dff  \cnt_reg[3] (.C(clk), .D(a1), .Q(a2));
  nlc_dff #(.INIT(1'b1)) \r_reg (.C(clk), .D(a2), .Q(a3));
  nlc_dff  \r_reg[0] (.C(clk), .D(a3), .Q(a4));
  nlc_dff  \m_reg[0][0] (.C(clk), .D(a4), .Q(a5));
  nlc_dff #(.INIT(1'b1)) \m_reg[0][1] (.C(clk), .D(a5), .Q(a6));
  nlc_dff  \g[0].r (.C(clk), .D(a6), .Q(a7));
  nlc_dff  \g[1].r (.C(clk), .D(a7), .Q(a8));
  initial q = 0;
  always @(posedge clk) q <= {a8, a7, a6, a5, a4, a3, a2, a1, a0};
endmodule
