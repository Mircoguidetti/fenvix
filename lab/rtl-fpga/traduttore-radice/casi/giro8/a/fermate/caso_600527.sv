module caso_600527(input clk, input [0:0] a1, input [2:0] a3, input [4:0] a5, input [7:0] a8, input [32:0] a33, input signed [0:0] s1, input signed [2:0] s3, input signed [4:0] s5, input signed [7:0] s8, input signed [32:0] s33, output reg signed [10:0] q0, output reg [64:0] q1, output reg [15:0] q2, output reg [30:0] q3, output reg signed [64:0] q4, output reg signed [7:0] q5);
  localparam signed [30:0] P0 = (shortint'((2'h1 == 6'h8)) | 5'h3);
  localparam P1 = (16'd0 && ((P0 ~^ 4'sh7) + !(33'h15e9d0a0)));
  localparam [2:0] P2 = P1;
  always @(posedge clk) begin
    q0 <= (s1 & 1'h1) ^ s3;
    q1 <= ~((P1 % ({2{8'(P2)}} ? (2'h2 ? P0 : 32'hcf9ef6e2) : P2)));
    q2 <= (16'she303 | ~^(((P1 !== 16'b000x001xxx0z0010) <= 32)));
    q3 <= $unsigned(~^((('1 <<< 3) / (4'sh0 > 1'sb1))));
    case (a1) (((!(33'sd0) ? (5'b11x11 ? 8'hf7 : P2) : (P2 % 32'hc7c7d359)) ? '0 : (P1 * 6'sh0)) - $signed($signed(4'h2))): q4 <= s33; (2'h3 << 4): q4 <= '1; default: q4 <= 32'shb1a7f82a; endcase
    q5 <= (P0 == 59);
  end
endmodule
