module t(input clk, input signed [3:0] i, input [7:0] d, output logic [7:0] y, output logic [7:0] m1);
 logic [7:0] m [-4:3];
 always_ff @(posedge clk) begin m[i] <= d; y <= m[i]; end assign m1 = m[-4];
endmodule
