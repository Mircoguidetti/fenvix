module s12(input clk, en, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
logic d; always_ff @(posedge en) d = ~d;
always_ff @(posedge clk) q <= {q, d};
wire x = d & clk; always_ff @(negedge x) r <= r + a;
endmodule
