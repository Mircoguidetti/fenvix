module f18_const_fn_param_x(input clk, input [3:0] a, output reg [3:0] q); localparam [3:0] DC = 4'bx; function automatic [3:0] f(input [1:0] s); case (s) 0: f = 1; 1: f = 2; default: f = DC; endcase endfunction always @(posedge clk) q <= (f(2'd2) == 4'd0) ? a : ~a;
endmodule
