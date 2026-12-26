// str1
module t(input [7:0] a, output logic [31:0] g, h); parameter S = "ab"; assign g = {S, S == "ab", S > "aa", 6'b0} ; assign h = 32'({16'h6162, 2'b11, 6'b0}); endmodule
