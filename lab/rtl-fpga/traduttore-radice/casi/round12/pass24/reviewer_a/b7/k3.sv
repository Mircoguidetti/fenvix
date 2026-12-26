module icg(input clk, en, te, output g); logic l; always_latch if (!clk) l = en | te; assign g = clk & l; endmodule
module k3(input clk, input [3:0] en, input te, input [7:0] d, output logic [3:0][7:0] q, output logic [7:0] sum);
for (genvar i = 0; i < 4; i++) begin : b wire g; icg u(.clk, .en(en[i]), .te, .g); always_ff @(posedge g) q[i] <= d + i; end always_ff @(posedge clk) sum <= q[0] + q[1] + q[2] + q[3];
endmodule
