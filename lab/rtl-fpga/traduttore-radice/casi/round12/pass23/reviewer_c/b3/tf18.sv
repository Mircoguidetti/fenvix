
module tf18(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [3:0] c; assign c=a; always_comb begin y=0; for(int i=-4;i<4;i++) if(c==i) y=i+10; end assign e=c>=-4&&c<4?32'(c+10):0; endmodule 
