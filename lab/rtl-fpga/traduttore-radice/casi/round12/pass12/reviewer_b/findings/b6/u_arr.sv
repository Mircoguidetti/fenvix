//T u_arr
module u_arr(input clk, input [30:0] a, input [8:0] b, input [1:0] i, input s, output logic [31:0] x, output logic [31:0] y, output logic [31:0] z);
 logic [1:0][31:0] r;
 always_ff @(posedge clk) begin r[0]<=(((~(a < 9'd3)) >> a[4:0]) >> i);
 r[1]<=b;
 end
 assign x=r[0], y=r[1];
 assign z=r[i[0]];
endmodule
