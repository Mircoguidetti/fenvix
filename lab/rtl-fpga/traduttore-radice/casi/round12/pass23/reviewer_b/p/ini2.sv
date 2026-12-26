module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [99:0] f(input logic [3:0] x); case(x) 0:return 100'h1; 1:return 100'h2_0000_0000_0000_0003; 2:return 5; 3: return 100'hf_ffff_ffff_ffff_ffff_ffff_ffff; 4:return 9; 5:return 77; 6:return 100'h123456789abcdef0123; 7:return 1; 8:return 8;9:return 99;default:return 100'habc_0000_0000_0000_0000; endcase endfunction
logic [99:0] q=f(3), p; initial p=f(6)^f(12); always_ff @(posedge clk) begin q<=f(a[3:0]); p<=q; end assign y=q[99:40]^p[59:0]; logic [99:0] u=100'hf_ffff_ffff_ffff_ffff_ffff_ffff,v=100'h123456789abcdef0123^100'habc_0000_0000_0000_0000; logic [3:0] z; always_ff @(posedge clk) begin u<=f(a[3:0]); v<=u; end assign r=u[99:40]^v[59:0];

endmodule
