module r3(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 integer c; logic [7:0] m [16]; always_ff @(posedge clk) begin if (!rst_n) c <= -1; else c <= a[4:0] - 1; if (c == 32'hFFFFFFFF) m[a[4:0]] <= d; end
 assign o = m[a[8:5]];
endmodule
