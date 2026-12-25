module e3(input clk, input en, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [8]; logic signed [3:0] s; always_ff @(posedge clk) s <= a[3:0];
 always_ff @(posedge clk) if (s >= 0) m[s + 1] <= d;
 assign o = m[a[2:0]];
endmodule
