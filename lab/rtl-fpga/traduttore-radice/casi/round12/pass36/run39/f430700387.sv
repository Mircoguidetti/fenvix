module case_430700387(input clk, input logic signed [7:0] a0, input logic signed [7:0] a1, input logic signed [95:0] a2, input logic signed [6:0] a3, output logic signed [32:0] ov0, output logic [7:0] ov1, output logic [69:0] ov2, output logic signed [16:0] ov3, output logic signed [31:0] ov4);
 logic signed [32:0] v0; logic [7:0] v1; logic [69:0] v2; logic signed [16:0] v3; logic signed [31:0] v4;
 always_ff @(posedge clk) begin
  v0 = a0;
  v1 = a1;
  v2 = a2;
  v3 = a3;
  v4 = a0;
  for (int i0 = 1; i0 >= 0; i0--) begin
    v4[24:22] = {2{(+ 1'(($unsigned(a2) inside {8'h1, 3'sh4, 32'sh80000000})))}};
    if (((v3 & v4) / ((32'(i0) >>> (2'((v2)))) | 2'sh1))) break;
    v1 = (((32'($countones(32'(i0))) - (~& v0)) - ($signed(a0) ? a1[7:7] : (8'sh1 ^ a1))) ? a2 : (a2 | v1));
    v2[47:43] = {$signed(({3{a2}} ? a1 : (v2 ^ a0))), (& (~ (32'(i0) & 1'sh1))), a0[7:6]};
  end
  case (a1)
    v4[{3'(v3)} +: 9]: begin
      v4 = a3;
      v3[6:3] = 8'sh85;
    end
    (a3 ? 8'hc0 : v3), a1[5:1]: begin
      for (int i0 = 0; i0 < 4; i0++) begin
        if ((v2 < v3)) begin
          v3 = ((~ {$unsigned(v0), (a2 + a0)}) & ($unsigned(((v4 <<< (3'((a1)))) % ((a3 ? v3 : a1) | 2'sh1))) inside {2'h1, 8'h1, 2'h0}));
          v4[31:17] = (a1 - (a2[{3'(a2)} +: 3] ~^ ($signed(v3) ^ $signed(32'(i0)))));
        end else begin
          v1++;
          {v1, v0} = (({1{(v2 ~^ 32'(i0))}} || $unsigned((32'(i0) < 32'(i0)))) ~^ ({1{(v0 >>> (1'((32'(i0)))))}} ~^ ((32'(i0) ^ 16'hffff) ? v1[7:3] : 3'(1'h0))));
        end
        v1[4:2] = ((^ a2[{3'(a3)} +: 3]) ? 3'h1 : 4'(((a2 / (a0 | 2'sh1)) + (a3 & 32'h1))));
        if (($signed(v2) % ((~^ v2) | 2'sh1))) continue;
        v0 &= ((- a2) ^ a3);
      end
    end
    v2, (v2 < 1'h1): begin
      v3[14:10] = (32'($countones(16'h0)) - $signed((a2 ~^ {2{v3}})));
      if (8'sh38) begin
        v1[5:1] = 32'($countones($signed(((a0 | a0) <= (32'shffffffff + v1)))));
        v3 = (- a1[7:6]);
        if (v0[29:25]) begin
          v4 &= ($signed(v4) >>> (1'((a3))));
          v3[14:5] = ((~ (a3 * (v4 / (a3 | 2'sh1)))) | ({(a3 % (v0 | 2'sh1)), 32'($countones(a2))} ~^ {(3'h6 ^ a0), {a3, v2, a2}, 3'sh4}));
        end else begin
          v0[11:6] = (v4 ? a0 : (v3[{3'(v2)} +: 5] * 2'sh2));
          v3[6:2] = (((~ a0) / (($unsigned(4'h1) % ((16'hffff ? a3 : a3) | 2'sh1)) | 2'sh1)) % ((32'h802a0a89 << (1'((v4)))) | 2'sh1));
        end
      end
    end
    default: begin
      if (v4) begin
        v3[6:5] = (8'sh1 & v1);
        v1 = (a3 | a1);
        v3 = a1;
      end else begin
        v4 = a2;
        v4[21:21] = (a2[74:24] ? {1{(v0 - (a3 ? a1 : v0))}} : (((a2 * v1) >>> (3'((a2)))) || 32'hffffffff));
        v1 -= ((v4 * a3) >>> (4'((2'sh3))));
      end
      if (v2) begin
        v4 >>= ((v4 % (v4 | 2'sh1)) >>> (2'((v2))));
        case ((v4[1:1] ? (32'shffffffff ^ a1) : $signed(1'sh1)))
          (8'h1 < 8'h0), (v4 ? v0 : 32'hf5f7957d): begin
            v0[28:28] = ((((a2 >>> (2'((v3)))) ~^ a1) ^ $signed(a2)) ~^ $unsigned((a2 - (v2 + 32'h0))));
          end
          $signed(a3), (~& 2'sh0): begin
            v3 ^= (v3 - v3);
            v1 = v0;
          end
          v1[3:3], 4'h8: begin
            v4[18:14] = $signed(({2{v1}} * (- (16'shffff / (2'sh0 | 2'sh1)))));
            v0[6:6] = v4;
            v3 = (v0 || (32'($countones(a3)) | 32'($countones({a2}))));
          end
          default: begin
            v0 = ((a0 + ($signed(v3) - (a2 * 8'h0))) & $signed(((a3 + 3'h1) + v1[6:3])));
          end
        endcase
        v3 = a1[1:1];
      end else begin
        v3[14:13] = v4[{3'(a3)} +: 2];
      end
    end
  endcase
  case ((v3 >>> (1'((v2)))))
    (~| v4), a1: begin
      if ((! ((a3 ? v2 : a1) % (v3[5:5] | 2'sh1)))) begin
        v1[7:1] = $signed((((~^ v2) ? (2'sh2 + a2) : (- v3)) / ($signed((a3 ^ v0)) | 2'sh1)));
        v4 = ((^ $unsigned(4'(v4))) > (~ ((v3 == 4'sh6) >> (6'((a3))))));
      end
      if ((a3[3:2] % (((v4 >= 4'he) * {2{1'h1}}) | 2'sh1))) begin
        v1[5:5] = 32'($countones(v3));
        v0 = (a0 ? ((32'($countones(a0)) ~^ (3'sh1 ? v1 : a3)) >>> (3'((3'h4)))) : ({3{($unsigned(a3) inside {16'h1, 3'h3, 8'h89})}} >= (v2[38:24] ? (v0 >= v0) : (v1 % (v0 | 2'sh1)))));
        v1--;
      end else begin
        if (3'h4) begin
          {v1, v2} = $signed((v3 >>> (1'((v4)))));
          v1[5:4] = ((- v2) && v2);
          v0--;
        end
        v1 = a3;
        v0[25:12] = (4'h0 & (((v4 ? 16'h0 : v3) ? (v3 || v2) : {a3, v2, a1}) != v1));
      end
      v3 = ((4'h4 && (v0[28:25] - (a1 / (a3 | 2'sh1)))) ^ ($unsigned((($unsigned(v1) inside {8'h80}) | (a0 < 32'h0))) inside {16'h1, 1'h0, 32'h0}));
    end
    a0: begin
      v3[10:3] = ({v3, v3} ? (~ a1) : ($unsigned((4'(v4) >>> (2'((a3))))) inside {16'h29f, 4'h1, 1'sh1}));
      v2++;
    end
    v3[{3'(a3)} +: 3]: begin
      if ($signed((16'sh0 - v2[47:42]))) begin
        v3--;
        v0 -= 1'sh1;
      end else begin
        v3 = 32'($countones((1'h0 ? 2'h2 : 1'((v3 | v4)))));
        {v1, v3} = (- ($unsigned(((v3 < v3) >>> (2'((v0))))) inside {1'h1}));
        v0 = a2;
      end
      if (((3'(v4) / (a0 | 2'sh1)) * a0)) begin
        v3 = (| 1'((v2 ? 4'h1 : (a2 - 1'h1))));
      end else begin
        if (v0[14:11]) begin
          v1[6:4] = ({8'h80} - 32'h80000000);
          v1[7:5] = ((16'((+ v3)) >> (6'((4'he)))) | (^ $signed((a0 / (v2 | 2'sh1)))));
        end else begin
          v3[16:15] = (($signed(a1) < (($unsigned(v2) inside {8'hff, 2'h0, 8'h0}) >>> (1'((v0))))) ? $signed((8'h0 & (- a1))) : ((v3 ? (+ v3) : 2'h1) | a3[6:6]));
          v2++;
        end
        v4 >>= a0[4:3];
        if (32'($countones(((32'h80000000 / (a3 | 2'sh1)) ~^ (16'h0 === v1))))) begin
          v0[32:32] = (3'((v1 >>> (2'((a2))))) & 16'h1);
          v0[25:1] = ((~| ((a1 ^ a0) >> (1'((a3))))) ^ 2'sh1);
        end else begin
          v1[6:2] = a0[6:3];
          v3[12:7] = (v2 ^ {3{(~ (16'hf47f & a2))}});
          v1 -= v4;
        end
      end
      if ((~& (a0 & $signed(1'sh0)))) begin
        v0 += {$signed(a2)};
      end else begin
        v4 |= ($unsigned((1'h1 ~^ v3)) inside {2'h1, 3'sh0, 16'h8000});
        v2 = {v4, v1};
      end
    end
    default: begin
      v1[6:1] = $signed(a0);
      case ({2{(32'shffffffff > a3)}})
        v2[61:20], (- v3): begin
          if (({(a1 ? v2 : a2)} ^ 4'(v2))) begin
            v1++;
            {v2, v1} = a3;
            v4 = (a2 + ({2{a0}} - (v1[7:5] | 8'sh1)));
          end else begin
            v4[22:0] = (a3 % (((v3 % ((3'sh5 ~^ v3) | 2'sh1)) | ((v3 & a2) ? (16'h8000 ? a1 : a0) : v1)) | 2'sh1));
          end
          v2[54:48] = v4[{3'(v1)} +: 8];
        end
        32'($countones(a3)), a3: begin
          v0[13:13] = ((((8'h0 >>> (2'((a3)))) == (a2 | 2'h2)) ^ ((v0 >>> (2'((a1)))) % ((& 3'sh1) | 2'sh1))) % ((a1 % (2'h0 | 2'sh1)) | 2'sh1));
          {v0, v4} = ((v0 < ({2{v0}} ~^ (a2 - a3))) ~^ 1'(($signed(32'hffffffff) >= 9'(a1))));
        end
        default: begin
          if ((($signed(v1) - 3'h1) === (16'(32'hffffffff) * (4'hf < a2)))) begin
            v3[10:0] = ((a0[5:3] && $signed((v2 ~^ v1))) >= a1);
            v4 = ((! 8'h0) ? (a1 || ((32'shffffffff * v2) <<< (2'((v1))))) : a3);
          end else begin
            v0 = (($unsigned(((~& a0) >>> (2'((16'sh8000))))) inside {4'shf}) >= {((v4 ? v0 : v0) ? (v4 + v2) : {2{v2}}), a3, (~ 3'(v3))});
          end
        end
      endcase
      if ({((v2 || 16'shd342) >= 4'h0)}) begin
        case (((a1 >>> (2'((v4)))) | 32'($countones(v0))))
          $signed(a1): begin
            v1[5:3] = ((($signed(v3) | (v4 && v2)) * v3[{3'(a2)} +: 5]) ~^ ((($unsigned(a3) inside {3'sh4}) && (v1 || a1)) >>> (1'((4'h8)))));
          end
          default: begin
            v4++;
          end
        endcase
      end else begin
        v2 = v3;
        if ((v0 - v1)) begin
          v0[32:16] = (~ ($unsigned((3'sh1 / (v4 | 2'sh1))) ~^ ((- a0) > (v3 ^ a3))));
        end else begin
          v2[13:11] = a3;
          v4[18:17] = v2[{3'(a1)} +: 7];
        end
      end
    end
  endcase
  v1 = v2;
  v4 = a1;
  ov0 <= v0; ov1 <= v1; ov2 <= v2; ov3 <= v3; ov4 <= v4;
 end
endmodule
