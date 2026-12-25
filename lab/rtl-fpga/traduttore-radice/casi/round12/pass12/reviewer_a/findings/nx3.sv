module nx3(input clk, input [7:0] a, b, input c, output logic [7:0] y, output [7:0] z);
 logic [7:0] n; function automatic [7:0] f(input [7:0] x); return x + 1; endfunction
 wire [7:0] u; inv i0(n, u);
 always_comb begin n = a; y = u; n = b; end
 logic [7:0] s; always_latch if (c) begin s = a; s = s ^ u; end assign z = s;
endmodule
module inv(input [7:0] a, output logic [7:0] y); always_comb y = ~a; endmodule
