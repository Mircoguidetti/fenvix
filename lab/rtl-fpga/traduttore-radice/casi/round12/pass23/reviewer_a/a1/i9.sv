//# i9
module t(input clk, input [7:0] a, output logic [99:0] o);
function automatic [99:0] f(input [2:0] x); case (x) 3'd0: f=100'h1234567890abcdef12345; 3'd1: f=100'h222222222222222222222; 3'd2: f=~100'h0; 3'd3:f=100'h47; 3'd4:f=100'h59<<90; 3'd5:f=100'h6a;3'd6:f=100'h7b; 3'd7: f=1; endcase endfunction
logic [99:0] s = f(3'd4) ^ f(3'd0); always_ff @(posedge clk) s <= {s[98:0], s[99]} ^ f(a[2:0]); assign o = s; endmodule
