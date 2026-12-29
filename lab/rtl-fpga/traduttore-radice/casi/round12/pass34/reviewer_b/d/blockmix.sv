module t(input logic clk, input logic [7:0] a, b, input logic s, output logic [7:0] y, z, output logic [8:0] c, output logic [7:0] acc);
 always_ff @(posedge clk) begin logic [8:0] tmp; logic [7:0] u; tmp = a + b; if (s) tmp ^= 9'h1f0; else tmp[3:0] = ~tmp[7:4]; c <= tmp; u = tmp[8:1]; y <= u; {z[3:0], z[7:4]} <= u - 1; for (int i=0;i<3;i++) u = {u[6:0], u[7]} + 8'(i); acc <= acc + u; end
endmodule
