module e1(input clk, input en, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [8];
 always_ff @(posedge clk) case (a[3:0]) 4'd3: m[a[6:4] + 1] <= d; default: m[a[7:4]] <= d; endcase
 assign o = m[a[10:8]];
endmodule
