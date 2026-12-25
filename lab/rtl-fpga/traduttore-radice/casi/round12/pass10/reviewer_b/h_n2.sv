module n2 #(parameter D=8)(input clk, input [15:0] a, output logic [15:0] y, z);
 function automatic [15:0] dv(input [15:0] x, input [15:0] d); return x / d; endfunction
 always_comb y = dv(a, 16'd8); integer m; always_comb begin m = D; z = a / m; end
endmodule
