module t_strc(input clk, input [1:0] a, output logic [31:0] o); localparam [8*4-1:0] S [4] = '{"ab", "abcd", "x", ""}; always_ff @(posedge clk) o <= S[a] ^ "zz"; endmodule
