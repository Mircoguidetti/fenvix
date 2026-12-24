//C clk=2
module v_noret(input [3:0] d, output [3:0] y); function automatic [3:0] f(input [3:0] x); if (x > 7) f = x - 1; endfunction assign y = f(d); endmodule
