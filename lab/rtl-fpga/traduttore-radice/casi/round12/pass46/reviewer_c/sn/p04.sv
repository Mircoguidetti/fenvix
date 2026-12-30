module p04(input clk, rst_n, input [7:0] d, output logic [7:0] q, output logic r2); // reset synchroniser
logic r1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {r2, r1} <= '0; else {r2, r1} <= {r1, 1'b1}; always_ff @(posedge clk or negedge r2) if (!r2) q <= 8'hee; else q <= q ^ d; endmodule
