module n4(input logic clk, input logic [1:0] m, input logic [7:0] a, b, output logic [7:0] y);
 logic [7:0] x [2]; wire [7:0] w = x[0] + x[1];
 always_comb begin y='0; x[0]=a; x[1]=b; case (m) 0: begin y=w; x[1]=a; end 1: y=w; 2: begin x[0]=b; y=w; end default:; endcase end
endmodule
