module p2(input \clk[0] , input \clk[1] , input [7:0] d, output logic [7:0] \q[0] , output logic [7:0] \q[1] );
 always_ff @(posedge \clk[0] ) \q[0] <= d;
 always_ff @(posedge \clk[1] ) \q[1] <= d + \q[0] ;
endmodule
