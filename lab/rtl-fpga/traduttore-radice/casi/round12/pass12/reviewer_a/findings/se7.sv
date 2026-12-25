module se7(input clk, input [95:0] b, input [70:0] c, output logic [31:0] w, output logic [71:0] z, output [31:0] q);
 function automatic [31:0] f(input [95:0] x); f = x[111:80]; endfunction
 assign w = b[100:69];
 assign z = b[130:59];
 assign q = f(b) ^ c[75:44];
endmodule
