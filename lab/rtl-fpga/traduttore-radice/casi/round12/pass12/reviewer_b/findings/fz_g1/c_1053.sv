typedef struct packed { logic [11:0] f0; logic [3:0] f1; logic [15:0] f2; logic [1:0] f3; } c_1053_t0;
typedef struct packed { c_1053_t0 f0; c_1053_t0 f1; logic signed [0:0] f2; logic [31:0] f3; logic [7:0] f4; } c_1053_t1;
typedef struct packed { logic [2:0] f0; logic signed [3:0] f1; logic [1:0] f2; } c_1053_t2;
module c_1053(input logic clk, rst_n, input c_1053_t1 i0, input logic [7:0] i1, input logic [0:31] i2, input logic [7:0][16:0] i3, output logic [15:0] o0, output logic [255:0] o1, output logic [1:0] o2, output logic [64:0] o3, output logic [1:0] o4);
  logic [15:0] v1 [8];
  logic [0:7][31:0] v2;
  logic [1:0] v3;
  logic [64:0] v4 [4];
  logic [1:0] v7;
  always_comb begin
    v4 = '{default: '0};
    v4[2'(i3)] = (((i2 & 1'd1) ? (v2[2] || i2[0+5'(i2)]) : (i3 | i3[3'(i3)])) < i3[6]);
    v4[1] &= (i3[7] != (v2 + 32'h80000001));
    v4[2'(v4[2'(i3)])] = ({i3[3'(i2)], 31'({4{i0.f4}}), 36'((v3 * i0.f4))} ^ (i3[3'(i3)] ? (i3[1] & i0.f1.f3) : {v4[2'(i3)], v3, v2[5]}));
  end
  assign v7 = v3;
  always_ff @(negedge clk or negedge rst_n) if (!rst_n) begin
    v1 <= '{default: '0};
    v2 <= 132;
    v3 <= '0;
  end else begin
    if (({i0.f4, v4[2'(i2)], 32'(i0.f0.f1)} ^ $unsigned(i1))) begin
      for (int i8=0; i8<4; i8++) begin
        v2[i8] <= (i0 inside {1, [0:7], 8'b10?1_??00});
        v1[3'(i2)] <= ((8'({<<4 {8'(3'd7)}}) ^ (32'h80000001 ? 16'd38667 : v3)) || (16'd20628 * {2{36'(i2)}}));
      end
      for (int i9=0; i9<8; i9++) begin
        v2[i9] <= {3{v2[6][0+5'(i3)]}};
        if (i0.f0.f2) begin
          v1[3'(32'd238949089)] <= (((v7[0+0] ^ i3) + (v1[3'(i9)] & 16'd38334)) != i3);
          v2[4] <= ((i0.f4 ~^ i1[0+0]) <<< 8);
        end
      end
    end
    else begin
      casez (3'(v4[2'(i0)][15+:3]))
        3'b0?0: begin
        case (5)
          3'b010: begin
          v3 <= (v2 ~^ v3);
          end
          3'b000: begin
          v3 <= (((i1 == v3) && (v4[2'(i0)][11+:1] ? v1[3'(i2)] : i1[0+4])) ^ (v3 & (i0.f4 ? v4[2'(i0)] : -5)));
          end
          default: begin
          v1[3'(v4[2'(i1)][2+:3])] <= ({4{v2}} ? (v4[3][53+:1] ^ (-5 | v4[2'(i3)][39+:3])) : 3'((3'd6 << 2)));
          v3 <= (v3[0+1'(i2)] >> 0);
          end
        endcase
        for (int i10=0; i10<8; i10++) begin
          v2[i10] <= ((i1[4:1] ? 8'd100 : v7) > (v7 || v1[0][6+:4]));
          v3 <= v1[5];
        end
        end
        3'b???: begin
        casez (1)
          3'b101: begin
          v1[4] <= ((32'h80000001 ^ 16'd14840) * v1[3'(i2)][10+:1]);
          v1[3'(v1[3][2+:3])] <= v2[3'(i0)];
          end
          3'b010: begin
          v3 <= 3'(i2);
          v3 <= v3;
          end
          default: begin
          v2[6] <= {3{36'(v2[1])}};
          v1[7] <= v7;
          end
        endcase
        case (3'(32'h80000001))
          3'b110: begin
          v1[3'(i0.f3)] <= {2{v3}};
          v2 <= (v4[0][40+:3] + ((^i0.f0.f3) ^ (v2[1] + 32'h80000001)));
          end
          3'b010: begin
          v1[3'(i3[3])] <= $unsigned(v3);
          end
          3'b000: begin
          v1[3'(v3)] <= (v2[3'(i2)] & {3{32'(v1[7][7+:4])}});
          end
          default: begin
          v2 <= ({v4[0][30+:1], 5'(40'({<<{40'(3'd2)}})), 36'((v3 != 8'd195))} ? (v4[2'(i0)][19+:1] ? (3'd4 | v7) : v4[3]) : ((|i0.f2) === {31'(i3), 2'(i1), 5'(v7)}));
          v1[3'(i2[0+19])] <= ((i3[3'(i1)] ^ {32'(i0), i2, 36'(i3[0])}) & i3);
          end
        endcase
        end
      endcase
    end
    v1[3'(i0.f2)] <= (i0.f4 > ({3{5'(i3[3'(i2)])}} - (i0 <= i1[2:2])));
    for (int i11=0; i11<2; i11++) begin
      v2[i11] <= ((v2 < 8'd22) ? i2 : (-5 >> 5'(i11)));
      if ({4{8'(i0.f4)}}) begin
        case (3'(32'h80000001))
          3'b011: begin
          v1[3'(i3[3'(i1)])] <= i1;
          end
          3'b100: begin
          v3[0+1'(i0.f2)] <= {4{2'(v1[3'(i3)])}};
          end
          default: begin
          v2[3'(5)][0+11] <= ((3'd5 - v4[2'(i1)][22+:3]) ^ i3);
          v3 <= {5'(16'({<<3 {16'(i0)}})), v1[3'(i2)]};
          end
        endcase
      end
      else begin
        v2[4][0+2] <= v4[2'(i2)][55+:3];
        v1[3'(v7[0+1])] <= (v3 ? i1[7:4] : v4[2'(i11)]);
      end
    end
  end
  assign o0 = v1[0];
  assign o1 = v2;
  assign o2 = v3;
  assign o3 = v4[2'(v1[3'(i3)])];
  assign o4 = v7;
endmodule
