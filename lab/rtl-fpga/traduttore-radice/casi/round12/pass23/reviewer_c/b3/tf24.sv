
module tf24(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:-4] v; assign v=a; always_ff @(posedge clk) begin y<=0; for(int i=-4;i<4;i++) if(v[i]) y<=i+4; end logic [7:0] w; assign w=a; always_ff @(posedge clk) begin e<=0; for(int i=0;i<8;i++) if(w[i]) e<=i; end endmodule 
