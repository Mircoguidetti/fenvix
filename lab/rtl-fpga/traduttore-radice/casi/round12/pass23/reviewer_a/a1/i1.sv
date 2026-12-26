//# i1
module t(input clk, input [7:0] a, output logic [7:0] o); 
function automatic [7:0] f(input [3:0] x); case (x) 4'd0: f=8'h11; 4'd1: f=8'h22; 4'd2: f=8'h35; 4'd3:f=8'h47; 4'd4:f=8'h59; 4'd5:f=8'h6a;4'd6:f=8'h7b;4'd7:f=8'h8c;4'd8:f=8'h9d; default:f=8'hff; endcase endfunction
logic [7:0] s; initial s = f(4'd3); initial begin o = s + f(4'd2); end
always_ff @(posedge clk) begin o <= o ^ a; end endmodule
