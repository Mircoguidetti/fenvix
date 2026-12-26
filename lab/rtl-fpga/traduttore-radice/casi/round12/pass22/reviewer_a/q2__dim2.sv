// dim2
module t(input [7:0] a, output logic [31:0] g, h); logic [2:9][7:0] v [5][3:1]; assign v = '{default:0}; 
assign g = {8'($bits(v[0])), 4'($low(v,3)), 4'($high(v,3)), 4'($unpacked_dimensions(v)), 4'($increment(v,3)), 8'($bits(v) >> 4)};
assign h = {8'd192, 4'd2, 4'd9, 4'd2, 4'hf, 8'd60}; endmodule
