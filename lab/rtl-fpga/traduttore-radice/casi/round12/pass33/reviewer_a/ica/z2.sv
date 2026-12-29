module t(input clk, input [7:0] a, input signed [2:0] b, output logic [5:0] y, z); function automatic signed [2:0] f(input signed [2:0] x); f = x; endfunction
 always_ff @(posedge clk) begin y <= $countones(f(b)); z <= $countones(a >= {5'd0,b}); end
endmodule
