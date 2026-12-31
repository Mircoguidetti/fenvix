//C v02 clk=2
// tile of 16 lanes x 4 SEW with 32-bit iterative multiply add, all lanes instanced with nested generate and interface-free structs; register slices for 2048 bit buses
module lane #(parameter W = 32)(input clk, rst_n, input logic v, input logic [1:0] sew, input logic [W-1:0] a, b, c, output logic [W-1:0] y, output logic ov);
  logic [3:0][3:0][15:0] pp; logic signed [63:0] s0, s1; logic [W-1:0] cq; logic [1:0] sq, vq;
  for (genvar i = 0; i < 4; i++) for (genvar j = 0; j < 4; j++) begin : p logic signed [8:0] x, z; wire hi = sew == 2 ? i == 3 : sew == 1 ? i[0] : 1'b1, hj = sew == 2 ? j == 3 : sew == 1 ? j[0] : 1'b1; assign x = {hi & a[8*i+7], a[8*i +: 8]}, z = {hj & b[8*j+7], b[8*j +: 8]}; always_ff @(posedge clk) pp[i][j] <= 16'(x * z); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {vq, ov} <= '0; else {ov, vq} <= {vq, v}; always_ff @(posedge clk) begin cq <= c; sq <= sew; end
  logic [W-1:0] r; always_comb begin s0 = '0; r = '0; case (sq) 0: for (int k = 0; k < 4; k++) r[8*k +: 8] = pp[k][k][7:0] + cq[8*k +: 8]; 1: for (int k = 0; k < 2; k++) r[16*k +: 16] = 16'(pp[2*k][2*k]) + (16'(pp[2*k+1][2*k]) << 8) + (16'(pp[2*k][2*k+1]) << 8) + cq[16*k +: 16]; default: begin for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) s0 += 64'($signed(pp[i][j])) <<< 8*(i+j); r = s0[31:0] + cq; end endcase end
  always_ff @(posedge clk) y <= r;
endmodule
module v02 #(parameter T = 4, L = 16)(input clk, rst_n, input [T-1:0] v, input [T-1:0][1:0] sew, input [T-1:0][L-1:0][31:0] a, b, c, output logic [T-1:0][L-1:0][31:0] y, output logic [T-1:0][L-1:0] ov);
  for (genvar t = 0; t < T; t++) for (genvar l = 0; l < L; l++) begin : g lane u(clk, rst_n, v[t], sew[t], a[t][l], b[t][l], c[t][l], y[t][l], ov[t][l]); end
endmodule
