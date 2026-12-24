module r4_scelta(input clk, input [7:0] a,b, input s, output logic [7:0] o0,o1);
 function automatic logic [7:0] sat(input logic [7:0] x); logic [7:0] t; t=x; if (x>8'd200) t = 8'd200; sat=t; endfunction
 logic [7:0] m [2]; always_comb m = '{s ? sat(a) : b, sat(b)}; assign o0=m[0], o1=m[1];
endmodule
