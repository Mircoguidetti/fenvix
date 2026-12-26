module nm1(input \clk+a , input [7:0] \d[0] , \d.0 , output logic [7:0] \q[0] , \q_0_ , started, turn);
always_ff @(posedge \clk+a ) \q[0] <= \d[0] ; always_ff @(negedge \clk+a ) \q_0_ <= \q[0] ^ \d.0 ; always_ff @(posedge \clk+a ) started <= turn + 1; always_ff @(negedge \clk+a ) turn <= started + \d.0 ;
endmodule
