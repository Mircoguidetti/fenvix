module dotp4(input logic clk, input logic [31:0] a, b, c, input logic [1:0] sgn, input logic [1:0] md, input logic cl, output logic [31:0] y, output logic [31:0] sh);
  logic signed [3:0][16:0] p; logic signed [1:0][33:0] h; for (genvar i=0;i<4;i++) assign p[i] = $signed({a[8*i+7]&sgn[0], a[8*i+:8]}) * $signed({b[8*i+7]&sgn[1], b[8*i+:8]}); for (genvar i=0;i<2;i++) assign h[i] = $signed({a[16*i+15]&sgn[0], a[16*i+:16]}) * $signed({b[16*i+15]&sgn[1], b[16*i+:16]});
  always_ff @(posedge clk) unique case (md) 2'd0: y <= c + 32'($signed(p[0])) + 32'($signed(p[1])) + 32'($signed(p[2])) + 32'($signed(p[3])); 2'd1: y <= c + $signed(h[0]) + $signed(h[1]); 2'd2: y <= a * b + c; default: y <= cl ? {4{a[7:0]}} : {a[7:0],a[15:8],a[23:16],a[31:24]}; endcase
  logic [3:0][7:0] bb; assign bb = b; always_comb for (int i=0;i<4;i++) sh[8*i+:8] = bb[i][2] ? b[8*bb[i][1:0]+:8] : a[8*bb[i][1:0]+:8];
endmodule
