module k3(input clk, en, f, input [7:0] a, output logic [7:0] q, r);
logic l; always_latch if (en) l = f;
always @(posedge clk) begin q <= $past(q, 2, l) + a; if ($rose(l)) r <= r + 1; end
endmodule
