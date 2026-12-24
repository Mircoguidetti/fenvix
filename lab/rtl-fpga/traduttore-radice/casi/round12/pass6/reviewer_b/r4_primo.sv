module r4_primo(input clk, input [7:0] a,b, output logic [7:0] o0,o1);
 function automatic logic [3:0] fs(input logic [7:0] x); for (int i=0;i<8;i++) if (x[i]) return 4'(i); return 8; endfunction
 logic [7:0] m [2]; always_comb m = '{8'(fs(a)), 8'(fs(b))}; assign o0=m[0], o1=m[1];
endmodule
