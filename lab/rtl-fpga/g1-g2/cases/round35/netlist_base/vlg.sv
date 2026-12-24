// post-synthesis netlist style (Vivado): bus count_reg and cells \count_reg[i]
module FDRE #(parameter INIT = 1'b0)(input C, input CE, input D, input R, output reg Q);
  initial Q = INIT;
  always @(posedge C) if (R) Q <= 1'b0; else if (CE) Q <= D;
endmodule
module FDSE #(parameter INIT = 1'b1)(input C, input CE, input D, input S, output reg Q);
  initial Q = INIT;
  always @(posedge C) if (S) Q <= 1'b1; else if (CE) Q <= D;
endmodule
module vlg(input clk, input rst, input en, output reg [2:0] q);
  logic [2:0] count_reg;
  wire [2:0] p_0_in;
  assign p_0_in = count_reg + 3'd1;
  FDSE #(.INIT(1'b1)) \count_reg[0] (.C(clk), .CE(en), .D(p_0_in[0]), .S(rst), .Q(count_reg[0]));
  FDRE #(.INIT(1'b0)) \count_reg[1] (.C(clk), .CE(en), .D(p_0_in[1]), .R(rst), .Q(count_reg[1]));
  FDRE #(.INIT(1'b0)) \count_reg[2] (.C(clk), .CE(en), .D(p_0_in[2]), .R(rst), .Q(count_reg[2]));
  initial q = 0;
  always @(posedge clk) q <= count_reg;
endmodule
