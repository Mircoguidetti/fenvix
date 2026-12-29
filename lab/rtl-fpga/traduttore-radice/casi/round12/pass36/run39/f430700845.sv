module case_430700845(input clk, input logic [15:0] a0, input logic [64:0] a1, input logic [7:0] a2, input logic [6:0] a3, output logic signed [11:0] ov0, output logic [2:0] ov1, output logic signed [11:0] ov2, output logic signed [63:0] ov3, output logic signed [15:0] ov4);
 logic signed [11:0] v0; logic [2:0] v1; logic signed [11:0] v2; logic signed [63:0] v3; logic signed [15:0] v4;
 always_comb begin
  v0 = a0;
  v1 = a1;
  v2 = a2;
  v3 = a3;
  v4 = a0;
  for (int i0 = 0; i0 >= 0; i0--) begin
    v4 = v0;
    if ((16'((a0 ? a0 : 2'sh1)) ? 32'(i0) : $signed(v0))) begin
      v4[10:10] = (32'(i0) & {(a3 && (v2 * a2))});
      case (((~& a1) != (1'h0 ~^ 32'h80000000)))
        (4'h8 ? v4 : a2), 32'(i0): begin
          v4[3:0] = $unsigned((a1 ? 3'((32'(i0) ? v4 : 32'(i0))) : (a0 - 2'h0)));
          v0[10:10] = ((a3[0:0] < a0) && ((v3 ? v4 : (a2 ? a0 : 32'(i0))) | $signed(32'sh0)));
          v1[0:0] = (v1 !== (9'((a0 ? v0 : v1)) ? ({a2} >> (6'((v0)))) : (~ (8'h1 < 32'(i0)))));
        end
        default: begin
          v4[9:1] = 1'h0;
          v1[2:0] = a1;
        end
      endcase
    end else begin
      v4[12:4] = ($signed(v3[53:5]) * $unsigned((| (v1 | a3))));
      case (v4)
        (32'(i0) <<< (2'((32'(i0))))), a2: begin
          v2[9:6] = ((^ ((a1 >>> (3'((v3)))) ^ (v4 * v3))) >= (((a3 <= a3) << (4'((a3)))) & ((v1 >= v4) ~^ (1'sh1 | 4'h1))));
          {v0, v4} = 32'(i0);
          v4[15:8] = v2;
        end
        default: begin
          v1 = ($signed((^ (1'sh0 | a0))) / (((16'hffff + (32'(i0) && v1)) > v3) | 2'sh1));
          v2[8:8] = a1[59:57];
        end
      endcase
      v0 = 16'(({(a0 ^ v0)} % ((32'shffffffff & (v0 - 32'h8b8ed7f9)) | 2'sh1)));
    end
    v0 = ((~ {a3[6:1], (~ 3'h7), 3'sh0}) ^ ((v3 ? a3 : (a0 + 32'(i0))) >>> (3'((a1)))));
  end
  v0 &= ((v4 < v0) + (2'h3 != 3'sh0));
  v1 = v1;
  case (((v4 <<< (2'((v4)))) >>> (1'((1'sh0)))))
    a3: begin
      v3 = (~ {1{({2{a2}} >>> (3'((v3))))}});
    end
    v3: begin
      {v4, v2} = v1[1:1];
    end
    default: begin
      for (int i0 = 0; i0 < 1; i0++) begin
        if (a1) begin
          v4[12:4] = ($unsigned((+ $signed(33'(32'hffffffff)))) inside {4'h0, 8'sh1, 1'sh0});
          v2[11:6] = 32'h0;
          v2[11:5] = 32'($countones(v2));
        end else begin
          v0[7:2] = (($unsigned(((3'sh0 + a2) >> (1'((a0))))) inside {3'h3}) & 32'(i0));
        end
        if (((a1 && 8'hff) ? (a3 ~^ a0) : (v0 + v4))) break;
      end
      case ((2'h3 < a2[2:1]))
        a0[15:13], (v2 || v4): begin
          v4 >>>= (+ v1);
          {v0, v4} = (~ 4'hf);
          if (v2) begin
            v4[7:6] = {2{(1'({v4, v2}) >>> (2'((a3))))}};
            v0[10:5] = (($unsigned(v2) inside {16'shffff, 1'h1, 32'sh80000000}) | (((v0 >>> (1'((16'h8000)))) & ($unsigned(a1) inside {1'h1, 32'h0})) ^ (- (v2 > v3))));
          end else begin
            v0[11:8] = (~& 3'h7);
          end
        end
        $signed(v2): begin
          v3[58:49] = v4[{3'(v3)} +: 6];
          v1[2:2] = v3;
          if (a2) begin
            v2 <<= ($unsigned(v4) inside {32'sh1});
            v3 *= ((v1 / (4'sh0 | 2'sh1)) ~^ v0);
            v2[9:5] = (1'sh1 + (a3 && v1[2:1]));
          end else begin
            v4[11:10] = {2{((a1[{3'(v2)} +: 1] ? (~& a1) : (v2 / (v4 | 2'sh1))) !== (- (a2 >= a2)))}};
          end
        end
        (v2 ? a3 : a3), (8'h24 && v4): begin
          if ({((3'h1 && v2) < v3)}) begin
            {v0, v2} = ((v0[{3'(a1)} +: 5] ? $signed((a2 & 8'hff)) : ({a3} ? $signed(1'h1) : (4'h2 & 32'hffffffff))) < {v2, v0});
            v2 *= ((a0 + a3) === a1[{3'(a1)} +: 1]);
          end else begin
            v4--;
            v0[11:8] = $unsigned((((v0 | a2) * (a2 >>> (1'((v2))))) ? {3{(~ 4'shf)}} : ((! 32'h80000000) !== (4'h0 ? a2 : v1))));
            v2 = ((v4 ? (32'($countones(v2)) >= $unsigned(v1)) : a1) == v2[{3'(v0)} +: 2]);
          end
          {v4, v2} = (~| ({3{(~& a1)}} >= v2));
        end
        default: begin
          v3[40:6] = ((~ ((3'sh4 < 32'h0) * ($unsigned(v0) inside {1'h1, 2'h3}))) || (~ v0));
          v3 = ($signed(((32'h0 - v1) && v1[2:1])) ? ((- a1) & $signed(32'($countones(v1)))) : (- v4));
        end
      endcase
      case (({v1} ~^ a1[51:47]))
        (v4 >>> (1'((v2)))), (- v0): begin
          v2 = (- ({3{(a2 * 3'sh1)}} !== 9'($unsigned(a0))));
        end
        v4[{3'(a2)} +: 4], v4: begin
          v2[5:0] = (32'($countones(((a0 ~^ a1) ? v0 : (~ v3)))) >>> (1'((1'sh1))));
          {v0, v2} = v4;
          v4[9:4] = 1'sh1;
        end
        default: begin
          if (v4) begin
            v4[10:4] = $signed({a0, ((1'h1 / (v0 | 2'sh1)) - (3'h4 < a1)), (a3 == (! v0))});
            v3[62:57] = (((v4 ? (a3 / (v1 | 2'sh1)) : (v3 || 1'sh1)) >>> (2'((a0)))) / (v4 | 2'sh1));
            v0[5:5] = $signed((32'($countones((8'sh1 >>> (3'((a2)))))) + a0[14:1]));
          end else begin
            v4[11:5] = (+ a3);
            v4 = 3'h0;
            v1[1:1] = v1;
          end
        end
      endcase
    end
  endcase
  v2 = (($unsigned(v1[0:0]) inside {4'h1, 3'h4, 32'shffffffff}) & $unsigned((~ (4'h8 % (a0 | 2'sh1)))));
  v1 += v3[47:46];
  ov0 = v0; ov1 = v1; ov2 = v2; ov3 = v3; ov4 = v4;
 end
endmodule
