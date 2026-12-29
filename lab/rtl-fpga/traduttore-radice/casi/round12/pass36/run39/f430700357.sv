module case_430700357(input clk, input logic signed [64:0] a0, input logic [11:0] a1, input logic signed [1:0] a2, input logic [1:0] a3, output logic [4:0] ov0, output logic [7:0] ov1, output logic signed [39:0] ov2, output logic [62:0] ov3);
 logic [4:0] v0; logic [7:0] v1; logic signed [39:0] v2; logic [62:0] v3;
 always_comb begin
  v0 = a0;
  v1 = a1;
  v2 = a2;
  v3 = a3;
  v0[2:1] = 32'($countones(((a0[{3'(a0)} +: 5] <<< (6'((a2)))) ? $signed((v2 & a3)) : (- $signed(8'h1)))));
  case (v2)
    $signed(a2), (a2 ^ a3): begin
      v0 = ((v0 ? ((a0 >> (5'((a2)))) ? (~ a3) : (v0 ? v0 : a1)) : (~ v1)) * (($signed(1'h0) ^ (v3 + a1)) << (6'((4'sh0)))));
      v2 = (33'((8'h0 != (v1 ^ a3))) | ((- (v1 % (1'h1 | 2'sh1))) && (v0 - v1)));
      if ({2{{4'h1, a1, (v0 < 16'h1)}}}) begin
        v3 = ($unsigned((((v2 ? a1 : a0) % ((v2 - a1) | 2'sh1)) / ($signed((+ v2)) | 2'sh1))) inside {2'sh0, 8'h1, 2'h0});
        v3 = ((+ 3'(3'sh1)) - ((v1[6:1] - {a1, 2'h1, a1}) < ($unsigned(v0[4:4]) inside {3'sh4, 16'h646d})));
        v0--;
      end else begin
        v1 = 2'h2;
        if (v1[7:7]) begin
          v1[5:2] = {((($unsigned(4'h1) inside {2'sh0, 32'h1f1b0aa1, 16'h0}) !== a2[1:1]) % (a2[1:1] | 2'sh1))};
          v1[7:5] = (~ v3);
          v1[7:7] = (((v3[38:25] ? (v1 | 3'h7) : (v3 << (4'((a2))))) ^ v2) ^ ((~^ (a2 ~^ a3)) ? 8'(v0) : (($unsigned(a1) inside {3'sh0}) + (v3 + a3))));
        end else begin
          v3[60:58] = ((- {(v2 >> (3'((a2)))), (32'sh80000000 & 32'hffffffff)}) | ($signed({v1}) ^ v1));
          v1[7:2] = ((((v1 ~^ a1) || (v3 * a3)) >> (5'((a0)))) ~^ {((v0 >= a1) ? 16'shd6bf : (v3 % (v2 | 2'sh1))), ((- v0) - {2{v2}}), v3});
          v2[25:12] = (- {1{32'($countones(8'hff))}});
        end
        case (((a2 >>> (2'((v1)))) ^ (a3 || a1)))
          (v1 == v1), (16'shffff >> (4'((v1)))): begin
            v2[38:12] = a2;
            v0[3:3] = 16'sh1;
            v1[7:7] = 1'h1;
          end
          default: begin
            v1 = (- v0);
            v1 = ($signed(((a1 << (3'((a2)))) ^ (a1 - v2))) ^ a3);
          end
        endcase
      end
    end
    default: begin
      case (a3)
        {32'h80000000, a1, a3}, (a2 ? 8'h1d : v0): begin
          if ({(- (v1 | v3)), (32'($countones(a1)) ? a3 : (v2 >= v3))}) begin
            v0[4:1] = a1;
            v0 = (v2 ^ (- 8'hff));
            v1 = (~^ ($signed(a1) + {3{2'h0}}));
          end else begin
            v2[31:6] = a3;
            v0[0:0] = $signed((((~ a0) | 1'h1) ^ a1));
            v3 = a3[1:0];
          end
        end
        (v2 ^ a2): begin
          if (v0) begin
            v0 -= v0;
            v0 = ($unsigned(((($unsigned(a0) inside {3'sh2, 8'h80}) && (a0 - a0)) >>> (1'((v2))))) inside {16'hffff});
          end else begin
            v3 = 3'h1;
          end
        end
        (16'sh3ebe & v3), a3: begin
          v3 = ({2{v3}} ? (16'h8000 / (a3 | 2'sh1)) : a3);
          v0 >>= v2[38:21];
          v0 = ((((v2 >= v1) != ($unsigned(a3) inside {1'h1, 8'sh0, 32'h0})) * (- (v1 >= a3))) >>> (2'((v3))));
        end
        default: begin
          {v3, v1} = (((4'(v3) ^ a1) | ($signed(v1) | (v1 % (a2 | 2'sh1)))) ? v3 : (((~^ v3) !== (4'hf < a3)) + ({3'h0} | (v2 >= v1))));
        end
      endcase
      v2 = ($signed(((~ 3'h1) ^ (v0 & a0))) >>> (2'((a0))));
      case (((- a0) - $signed(v2)))
        16'hffff: begin
          case (v0[1:0])
            (8'h0 | a1): begin
              v3 = (~^ (v2[37:16] ~^ v2));
              v2 *= 8'sh0;
              v0[4:4] = a0[{3'(a1)} +: 5];
            end
            a2, (- 4'h0): begin
              v0[4:1] = (((4'h1 >= 33'(a3)) ? {3{$signed(v3)}} : a1[{3'(v2)} +: 5]) ^ ((v2 % ($signed(v3) | 2'sh1)) - v2));
              v3[26:25] = (^ ((v1 | (a3 / (v1 | 2'sh1))) && ($signed(4'h8) - (v0 & a1))));
            end
            default: begin
              v0[4:3] = ($signed($unsigned(32'($countones(8'h1)))) ? $signed((a3 ? a2[1:1] : (a0 / (2'sh3 | 2'sh1)))) : (~ ((3'h7 * v1) >>> (1'((1'h1))))));
              v2 = $unsigned(v1);
              v0[4:1] = (16'shcc23 ? (v2 || ((v3 + v2) >>> (2'((a2))))) : v3);
            end
          endcase
          {v2, v0} = (((! 3'h0) ^ v3) < a2);
        end
        (v2 >>> (3'((a3)))), v2: begin
          case (a0)
            (a3 / (a0 | 2'sh1)): begin
              v0[3:1] = v2;
              v0[2:1] = a2;
              v3[27:25] = a2;
            end
            a0: begin
              v3[62:26] = ($unsigned(((a3 & v0) <= (1'(v1) - v2))) inside {4'h0, 2'sh3});
            end
            (a0 - a2): begin
              v3 = (1'h1 ? (- (- (~| v1))) : v2);
              v0[3:3] = a2[1:1];
              v3 &= {32'($countones(a3))};
            end
            default: begin
              v0[4:1] = (^ {3{v3}});
              v0[3:3] = (+ (~ ((a0 >> (2'((8'sh0)))) || {a2, v0})));
              v2[26:20] = a0;
            end
          endcase
        end
        default: begin
          v2 = ($unsigned(a2[1:0]) inside {16'h8000, 16'sh0});
        end
      endcase
    end
  endcase
  {v3, v0} = ($unsigned(($unsigned(a2) inside {8'sh18, 16'sh1})) inside {16'h0, 3'h0, 32'h80000000});
  v2 = (({v1, (~ v1)} - (32'sh80000000 | v1)) ~^ (32'shc95a86e6 || ((v0 / (a3 | 2'sh1)) % (2'h1 | 2'sh1))));
  v1[4:4] = a0;
  v3[61:40] = ((((v2 ^ v1) / ({3'h1, v1, v1} | 2'sh1)) << (5'((v0)))) % ({1{v0[2:2]}} | 2'sh1));
  if (v1[7:2]) begin
    if (($signed(v2) ? ((v0 - a0) >= 32'h1) : v0)) begin
      v0++;
      v0[3:0] = $signed({((16'hffff ~^ v1) & a3)});
    end else begin
      {v1, v3} = a3;
      if (2'h3) begin
        v3[50:49] = ((((v2 > a1) ^ (a1 ^ a2)) >> (2'((v2)))) != (((a1 % (4'h0 | 2'sh1)) * $signed(v0)) % (v3 | 2'sh1)));
        v2 = ({v1[7:6], ($signed(v2) & ($unsigned(a3) inside {4'h0, 4'h1}))} >= 4'h8);
      end else begin
        v0[4:2] = v1;
        v3 = a3;
      end
    end
    case ((a1[11:2] >> (5'((a0)))))
      32'($countones(a3)): begin
        if (v2) begin
          v0[4:4] = (32'shffffffff < (v1 + {$signed(a2)}));
        end else begin
          v0 = v1;
          v3[39:11] = (v2 >>> (1'((a1))));
          v0[1:0] = 32'sh0;
        end
        if ((((v0 !== a1) >>> (1'((a2)))) ? $signed(a1[{3'(v2)} +: 5]) : ((a2 & a2) ? {2{v3}} : 1'(v2)))) begin
          v0 = ((a0 < ({v2, v2, a2} ? v1 : (16'h975b & v1))) ~^ ($signed((v0 ~^ a1)) ? {1{$signed(v1)}} : ((16'h8000 ? 1'h1 : v3) >>> (4'((v2))))));
          v2 = ((((a2 && a1) - a2) + (~& a1)) ^ (+ (& 3'h1)));
        end else begin
          v1 ^= ((v3 + 3'h7) !== $unsigned(32'shbbbf2eae));
        end
      end
      (a2 | 1'h1), (2'h2 << (6'((a0)))): begin
        v3 = ((v1 * 16'h1) && a0);
        v2 = (($unsigned(33'(a1[{3'(v2)} +: 3])) inside {32'h80000000}) ? v1 : ({(a2 ? v2 : v3), (- v2)} & (+ a2)));
        v0++;
      end
      default: begin
        case ((32'($countones(a1)) ~^ 32'($countones(a1))))
          (v2 ? 8'sh0 : v1): begin
            v2 -= v2;
            {v0, v1} = ((a0[52:18] ^ (16'he1cb ~^ {32'h4a237163, a0, v0})) & (- ((1'sh1 || 3'sh7) >= $signed(a0))));
            v3[54:52] = (a0 ^ (~ ((v3 ? v0 : a0) < {3{v0}})));
          end
          8'(a3): begin
            v3[60:40] = a3;
            {v3, v0} = (- $signed((32'($countones(v3)) << (5'((8'h1))))));
          end
          default: begin
            v2[39:38] = $unsigned(((- (1'h1 ^ a1)) ? 32'($countones((v1 >>> (3'((v2)))))) : (- (16'sh0 >= a1))));
            v2[25:18] = ((((~& a0) || $signed(v2)) >> (6'((a1)))) >>> (2'((v0))));
            v1[7:7] = (a0[51:45] * ({(v3 ~^ v2), (a1 <<< (1'((1'sh1)))), {v0, a3}} * 32'($countones((v2 ~^ a2)))));
          end
        endcase
        {v0, v3} = ((((v3 != v0) + {3'h7, a2}) + (a2 >= (a3 ^ 2'h1))) ~^ v1[5:1]);
      end
    endcase
  end
  v2--;
  ov0 = v0; ov1 = v1; ov2 = v2; ov3 = v3;
 end
endmodule
