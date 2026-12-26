module v4(input clk, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
logic d; logic [2:0] s = 5; always @(posedge clk) begin s <= {s[1:0], a[0]}; d <= s[2]; end
wire pulse = s[2] & ~d; always @(posedge pulse) q <= q + 1; always @(edge d) r <= r + a;
endmodule
