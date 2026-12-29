//C clk=4,ck2=6@1 rst
module c_c_multi_0(input clk, ck2, rst, input [2:0] a, b, s, input [1:0] i, output [0:0] ov0_0, output [1:0] ov1_0, output [0:0] ov2_0, output [1:0] ov3_0);
  logic [0:0] v0;
  logic [1:0] v1;
  logic [0:0] v2;
  logic [1:0] v3;
  assign ov0_0 = v0;
  assign ov1_0 = v1;
  assign ov2_0 = v2;
  assign ov3_0 = v3;
  always @(posedge clk) begin  v0 = v0; v0 = i; v0 = (v2^v1);  end
  always @(negedge ck2 or posedge rst) begin if (rst) begin v1 <= 1; v2 <= 0; end else begin v2 <= v3; v1 <= (v3[0]^a[1:0]); end end
  always @(posedge clk or posedge rst) begin if (rst) begin v2 <= 1; v3 <= 0; end else begin v3 <= a[1:0]; v3 <= a[1:0]; end end
endmodule
