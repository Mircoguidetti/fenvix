module n8(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [8]; function automatic logic [3:0] nx(input [2:0] p); return p + 4'd1; endfunction
 always_ff @(posedge clk) m[nx(a[2:0])] <= d;
 assign o = m[a[5:3]];
endmodule
