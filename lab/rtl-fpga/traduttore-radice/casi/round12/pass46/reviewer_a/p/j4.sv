module j4(input clk, input [255:0] v, input [8:0] i, input [15:0] a, output logic [15:0] q, output logic [15:0] o);
 logic [15:0] s; always_comb begin s = v[i +: 16]; o = (a > 16'd40000) ? s + a : a; end always_ff @(posedge clk) q <= (i < 9'd241) ? s ^ q : q + 1;
endmodule
