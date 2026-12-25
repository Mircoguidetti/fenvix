module q02(input logic clk, input logic [2:0] sel, input logic [7:0] d [8], output logic [7:0] y, output logic [7:0] z [4], output logic eq, output logic [7:0] mn);
 logic [7:0] s [8]; always_ff @(posedge clk) s <= d; assign y = s[sel]; assign z = s[4:7]; assign eq = s[0:3] == s[4:7];
 always_comb begin mn = s[0]; foreach (s[i]) if (s[i] < mn) mn = s[i]; end endmodule