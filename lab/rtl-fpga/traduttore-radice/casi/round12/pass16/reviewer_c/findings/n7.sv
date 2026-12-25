module n7(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [8]; task automatic wr(input [3:0] p, input [7:0] v); m[p] = v; endtask
 always_ff @(posedge clk) wr(a[2:0] + 1, d);
 assign o = m[a[5:3]];
endmodule
