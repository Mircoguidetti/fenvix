module n3(input logic clk, input logic [1:0] m, input logic [7:0] a, b, output logic [7:0] y);
 logic [7:0] x; wire [7:0] w = x + 8'd1;
 always_comb begin y='0; x='0; for (int i=0;i<3;i++) begin if (i==1) y=w; if (m[0]) x=x+a; end end
endmodule
