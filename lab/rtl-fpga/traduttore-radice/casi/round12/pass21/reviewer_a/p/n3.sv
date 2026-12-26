 module sub(input clk, input [7:0] d); reg [7:0] q=0; always @(posedge clk) q<=d; endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 sub i0(clk,a); sub i1(clk,b); logic [31:0] y=0; always_ff @(posedge clk) y<={$past(i0.q),$past(i1.q)}; reg [7:0] a1=0,a2=0,b1=0,b2=0; reg [31:0] z=0; always_ff @(posedge clk) begin a1<=a; a2<=a1; b1<=b; b2<=b1; z<={a2,b2}; end assign g=y; assign h=z;
endmodule
