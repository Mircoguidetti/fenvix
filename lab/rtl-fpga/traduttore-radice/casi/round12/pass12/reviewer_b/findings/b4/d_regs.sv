//T d_regs
module d_regs(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
logic [7:0] r1, r2; always_ff @(posedge clk) begin r1 <= a; r2 <= a; end assign y = r1/r2; assign z = r1 / (r2+0);
endmodule
