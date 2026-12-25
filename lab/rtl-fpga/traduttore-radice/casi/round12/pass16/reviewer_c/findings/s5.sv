module s5(input clk, input signed [7:0] x, input [2:0] ptr, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [8];
 always_ff @(posedge clk) if (x > 8'h7F) m[ptr + 1] <= d;
 assign o = m[ptr];
endmodule
