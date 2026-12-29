module t(input logic clk, input logic [31:0] d, input logic [0:127] s, input logic [2:0] a, input logic [1:0] p, input logic [15:0] v, output logic [31:0] q, output logic [7:0] r[16], output logic [7:0] w[4], output logic [7:0] y);
 always_ff @(posedge clk) begin for (int i=0;i<32;i+=8) q[i +: 8] <= d[24-i +: 8]; for (int i=0;i<16;i++) r[i] <= s[i*8 +: 8]; y <= v[{p,3'b0} +: 8]; end
 for (genvar g=0; g<4; g++) begin : k logic [10:0] z; assign z={v[2:0],d[7:0]}; always_ff @(posedge clk) begin w[g][0] <= z[a+g]; w[g][7:1] <= d[g*8+1 +: 7]; end end endmodule
