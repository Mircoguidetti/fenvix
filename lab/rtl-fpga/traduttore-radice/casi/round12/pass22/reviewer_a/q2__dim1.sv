// dim1
module t(input [7:0] a, output logic [31:0] g, h); logic [2:9][7:0] v [5][3:1]; assign v = '{default:0}; 
assign g = {4'($size(v)), 4'($size(v,2)), 4'($size(v,3)), 4'($size(v,4)), 4'($left(v,2)), 4'($right(v,3)), 4'($increment(v,2)), 4'($dimensions(v))};
assign h = {4'd5, 4'd3, 4'd8, 4'd8, 4'd3, 4'd9, 4'd1, 4'd4}; endmodule
