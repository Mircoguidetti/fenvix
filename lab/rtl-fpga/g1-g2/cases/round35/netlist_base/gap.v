// post-synthesis netlist style (Vivado): bus count_reg and cells \count_reg[i]
module FDRE #(parameter INIT = 1'b0)(input C, input CE, input D, input R, output reg Q);
  initial Q = INIT;
  always @(posedge C) if (R) Q <= 1'b0; else if (CE) Q <= D;
endmodule
module FDSE #(parameter INIT = 1'b1)(input C, input CE, input D, input S, output reg Q);
  initial Q = INIT;
  always @(posedge C) if (S) Q <= 1'b1; else if (CE) Q <= D;
endmodule
module gap(input clk, input rst, input en, output reg [2:0] q);
  wire c0, c1, c2;
  wire [2:0] count_reg = {c2, c1, c0};
  wire [2:0] p_0_in;
  assign p_0_in = count_reg + 3'd1;
  FDRE #(.INIT(1'b0)) \count_reg[0] (.C(clk), .CE(en), .D(p_0_in[0]), .R(rst), .Q(c0));
  FDRE #(.INIT(1'b0)) \count_reg[3] (.C(clk), .CE(en), .D(p_0_in[1]), .R(rst), .Q(c1));
  FDRE #(.INIT(1'b0)) \count_reg[2] (.C(clk), .CE(en), .D(p_0_in[2]), .R(rst), .Q(c2));
  initial q = 0;
  always @(posedge clk) q <= count_reg;
endmodule
