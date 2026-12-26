module es1(input clk, input [3:0] \a.b , output logic [3:0] \q[0] , output [3:0] \$x ); always_ff @(posedge clk) \q[0] <= \a.b + \q[0] ; assign \$x = ~\q[0] ; endmodule
