//# i2
module t(input clk, input [7:0] a, output logic [7:0] o); 
logic [3:0] i=5; logic [7:0] y;
always_comb case (i) 4'd0: y=8'h11; 4'd1: y=8'h22; 4'd2: y=8'h35; 4'd3:y=8'h47; 4'd4:y=8'h59; 4'd5:y=8'h6a;4'd6:y=8'h7b;4'd7:y=8'h8c;4'd8:y=8'h9d; default:y=8'hff; endcase
logic [7:0] q; always_ff @(posedge y[0] or posedge clk) if (y[0]) q <= 8'h77; else q<= q+1;
always_ff @(posedge clk) i <= i + a[3:0]; assign o=q; endmodule
