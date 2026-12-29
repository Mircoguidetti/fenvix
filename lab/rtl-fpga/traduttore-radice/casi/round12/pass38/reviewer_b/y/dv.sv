module dv(input clk, input signed [31:0] a, b, input signed [63:0] c, d, input signed [7:0] e, f, input signed [71:0] g, h, output logic signed [31:0] q, qm, output logic signed [63:0] r, rm, output logic signed [7:0] s, output logic signed [71:0] t);
 always_ff @(posedge clk) begin q <= a / b; qm <= a % b; r <= c / d; rm <= c % d; s <= e / f; t <= g / h; end
endmodule
