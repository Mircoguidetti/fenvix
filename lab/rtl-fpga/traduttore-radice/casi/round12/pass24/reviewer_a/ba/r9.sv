module r9(input clk, output [7:0] o, output e1); 
function automatic logic [7:0] f(input int m); logic [3:0] v; logic [2:0] j; v = 0; j = 0; while (j < m) begin v[j] = ~j[0]; j = j + 1; end f = v; endfunction
localparam logic [7:0] K = f(6); assign o = K; assign e1 = K != 5;
endmodule
