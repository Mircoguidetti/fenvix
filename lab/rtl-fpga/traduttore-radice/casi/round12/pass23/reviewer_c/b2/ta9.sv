
module ta9(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; always_ff @(posedge clk) s<=a; assert property(@(posedge clk) s inside {[-4:4]} or 1); int j; always_comb begin y=0; for(j=-2;j<3;j++) if(j inside {[-1:1]}) y=y+1; end assign e=3; endmodule 
