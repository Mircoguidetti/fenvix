module s1(input clk, output [7:0] o, output e1); 
function automatic logic [7:0] f(input int m); logic [3:0] v; v = 0; v[m] = 1; v[m-:2] = 3; if (v[m+1]) v[0] = 1; {v[m], v[1]} = 2'b01; f = v; endfunction
localparam logic [7:0] K = f(4); assign o = K; assign e1 = K != 8'h0a;
endmodule
