module t #(A=4, B=4)(input logic clk, input logic mode, sgn, input logic [15:0] a, b, output logic [31:0] y, output logic signed [15:0] dot, output logic [33:0] w);
 // int4 int8 int16 fused multiplier from 4x4 blocks; booth radix 4; wallace
 logic [3:0][3:0] an, bn; assign an = a, bn = b; logic signed [9:0] pp [4][4]; 
 for (genvar i = 0; i < 4; i++) for (genvar j = 0; j < 4; j++) begin wire sa = sgn & (mode ? i[0] : i == 3), sb = sgn & (mode ? j[0] : j == 3); always_comb pp[i][j] = $signed({sa & an[i][3], an[i]}) * $signed({sb & bn[j][3], bn[j]}); end
 logic signed [33:0] s; always_comb begin s = 0; for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) s += 34'(pp[i][j]) <<< (4 * (i + j)); end
 logic signed [16:0] d0, d1; always_comb begin d0 = pp[0][0] + (17'(pp[1][0]) <<< 4) + (17'(pp[0][1]) <<< 4) + (17'(pp[1][1]) <<< 8); d1 = pp[2][2] + (17'(pp[3][2]) <<< 4) + (17'(pp[2][3]) <<< 4) + (17'(pp[3][3]) <<< 8); end
 logic signed [31:0] bo; always_comb begin bo = 0; for (int i = 0; i < 16; i += 2) case ({b[i+1], b[i], i == 0 ? 1'b0 : b[i-1]}) 3'b001, 3'b010: bo += 32'($signed(a)) <<< i; 3'b011: bo += 32'($signed(a)) <<< (i + 1); 3'b100: bo -= 32'($signed(a)) <<< (i+1); 3'b101, 3'b110: bo -= 32'($signed(a)) <<< i; default: ; endcase end
 always_ff @(posedge clk) begin y <= mode ? bo : s[31:0]; dot <= 16'((d0 + d1) >>> 1); w <= s; end
endmodule
