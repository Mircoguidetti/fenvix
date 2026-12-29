module n2(input logic clk, input logic [1:0] m, input logic [7:0] a, b, output logic [7:0] y);
 logic [7:0] x; wire [7:0] w = x + 8'd1;
 always_comb begin y='0; if (m[0]) x=a; else x=b; y=w; if (m[1]) x=a^b; end
endmodule
