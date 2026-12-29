module c_y_nest_2(input clk, input [2:0] x,y,z,w, input [1:0] s0, input [7:0] a,b,c, output logic [7:0] t [0:2], output logic [7:0] v);
always_ff @(posedge clk) begin : P t[0] <= 8'hff; end
endmodule
