module l6(input clk, we, input [7:0] a, b, output logic [7:0] q, r, s);
logic d1 = 1; always_ff @(posedge clk) d1 <= we; wire p = d1 | we; 
always_ff @(posedge clk or negedge p) if (!p) q <= '1; else q <= q - 1;
initial r = 8'h3c; always_ff @(posedge clk) if (a == b) r <= 0; else r <= {r[6:0], ^r};
logic [7:0] c; initial begin c = 1; for (int i = 0; i < 3; i++) c = c * 3; end always_ff @(negedge clk) c <= c + r; assign s = c;
endmodule
