module s2(input clk, output [7:0] o, output e1); 
function automatic logic [7:0] f(input int m); logic [3:0] v; v = 4'b0110; f = {4'd0, v} >> 1; case (v[m]) 1'b0: f[0] = 1; default: f[0] = 0; endcase f = f | h(v[m - 1]) << 4; endfunction
function automatic logic [3:0] h(input x); return x ? 4'd9 : 4'd2; endfunction
localparam logic [7:0] K = f(5); assign o = K; assign e1 = 0;
endmodule
