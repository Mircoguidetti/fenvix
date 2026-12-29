module case_430700495(input clk, input logic [4:0] a0, input logic signed [3:0] a1, input logic [32:0] a2, input logic signed [11:0] a3, output logic signed [16:0] ov0, output logic signed [69:0] ov1, output logic [62:0] ov2, output logic [32:0] ov3);
 logic signed [16:0] v0; logic signed [69:0] v1; logic [62:0] v2; logic [32:0] v3;
 always_ff @(posedge clk) begin
  v0 = a0;
  v1 = a1;
  v2 = a2;
  v3 = a3;
  if ((a3[{3'(v2)} +: 3] ? ((~& a3) ~^ (v1 ^ 32'hffffffff)) : (16'hb120 >>> (1'((v1)))))) begin
    v0 = (8'h3c ? (($signed(4'hf) < (a1 >>> (1'((v1))))) ~^ ($unsigned((v0 & v0)) inside {16'h8000, 4'hf, 32'h80000000})) : (((a3 >> (5'((v1)))) && 8'haf) / (4'hf | 2'sh1)));
    if (v2) begin
      case (32'($countones(v2)))
        a3, a1: begin
          v2 = 32'($countones(v1));
          v1 = {(((a2 + a0) >> (3'((4'h1)))) << (5'((a3)))), (((32'h1 ? v3 : a0) >>> (2'((a2)))) ? (~ (a0 * v3)) : {2{v1}}), 8'hff};
        end
        ($unsigned(v2) inside {1'sh1}): begin
          v2 = ($signed(($unsigned(32'($countones(a3))) inside {2'sh3, 8'h80})) || {a3, a2});
        end
        (2'h3 < a1), (a3 & v3): begin
          v0[10:4] = $signed((((- 2'sh3) < (a0 > a1)) ^ 4'h7));
          v1[52:28] = (a0 ? (8'h1 ? (32'h31d193de ^ (v1 | a3)) : ($unsigned(4'hf) inside {16'hffff, 1'h1})) : (($signed(a1) >> (1'((a0)))) !== ((3'h4 >>> (1'((v2)))) & (v3 ? v2 : a2))));
          {v0, v1} = {1{a2}};
        end
        default: begin
          v0[1:0] = a3;
          v3 = a3;
          v0 -= $unsigned((a0 === 8'h80));
        end
      endcase
    end
    if ((((v0 ? a3 : a1) >>> (3'((v2)))) > 2'sh3)) begin
      v1 = ((- (~ (v0 < a0))) ? v2 : 33'((+ (~| 4'h1))));
      v1 = ({a1} ~^ (v2 ~^ (+ (2'h3 >>> (2'((v1)))))));
      if ((a0 ~^ ($unsigned(a1) - v0))) begin
        {v1, v0} = v3;
      end else begin
        {v2, v3} = (a3 >>> (4'((3'sh4))));
        v3 = v1;
      end
    end else begin
      case (16'({16'h1, a1}))
        (a0 + 3'h0), (v1 / (v3 | 2'sh1)): begin
          v3--;
        end
        default: begin
          v3[31:31] = a3;
          v2[56:13] = ($unsigned(8'(v3[28:10])) inside {4'hf, 4'hf, 4'h4});
          v0++;
        end
      endcase
      {v1, v0} = (((a0[3:3] - {2{a3}}) ? (8'(32'h0) - (a2 < 32'h1)) : ($unsigned(33'(3'sh1)) inside {3'h6})) / ((({2{a0}} ? {1{v3}} : (v0 + a1)) >= 4'((8'hff || v2))) | 2'sh1));
      v1[67:55] = ((((1'h1 & a3) | a0) ? 32'($countones(a3[10:3])) : 32'($countones($unsigned(v0)))) != (a3 - ((a0 >>> (2'((16'h8000)))) - (v0 == v1))));
    end
  end else begin
    v2 = 16'h8000;
    case (({a3} ? (3'h7 ~^ 2'h0) : (v3 ^ 16'sh8000)))
      (a2 >= v0): begin
        case (((v1 ~^ a1) ? a0 : a3[{3'(v1)} +: 1]))
          a2[{3'(a3)} +: 2], (2'sh1 + a0): begin
            v0 = v0[14:14];
          end
          default: begin
            v2[50:3] = v0;
            v1 >>>= (9'(a0) & a0);
            v1 = ({3{(8'(v0) / (33'(2'h0) | 2'sh1))}} > 8'h39);
          end
        endcase
        v0++;
      end
      default: begin
        v0++;
      end
    endcase
  end
  v1 = ((~& v1) ^ (((v1 << (4'((v3)))) - a2) === ((v2 << (4'((a2)))) << (1'((a2))))));
  for (int i0 = 0; i0 < 3; i0++) begin
    if (a2) begin
      v2[18:0] = {2{($unsigned(((v2 <<< (4'((a0)))) + ($unsigned(a0) inside {8'shff}))) inside {8'h1, 1'h1})}};
      v1[55:49] = 32'(i0);
    end else begin
      if ((32'(i0) & ((v3 ~^ 32'(i0)) + v3))) begin
        v2 = v3;
      end
      v1[39:21] = v1[{3'(v3)} +: 4];
    end
    v1++;
    if ($signed((v1 && 32'(i0)))) break;
    if ((($unsigned(v0) & (~ 1'h1)) | (- (16'shc392 % (3'h4 | 2'sh1))))) begin
      v3 = 8'(((32'(i0) % ({a0, a0, a2} | 2'sh1)) ? ((32'h0 ? v3 : 2'h1) & (v0 >>> (4'((32'(i0)))))) : (v3 - (32'(i0) === 32'(i0)))));
      case (v2[{3'(a1)} +: 4])
        v2: begin
          {v2, v3} = (({3{{3{v3}}}} | a3) <<< (2'((32'(i0)))));
          v3[32:32] = ((a3 >>> (3'((v1)))) * (((a1 || v3) ~^ {2{v0}}) ^ {(a2 / (v0 | 2'sh1)), (a1 && v3), 32'(i0)}));
        end
        (16'h0 == v3), 32'($countones(a2)): begin
          v0[6:1] = {32'(i0)};
          v0--;
          v3[11:0] = v2;
        end
        $signed(32'(i0)): begin
          {v0, v3} = 32'sh2ac81402;
        end
        default: begin
          v1 = (v0 === {(v1 - (a1 / (16'h0 | 2'sh1))), ((2'h1 > a0) == a3[{3'(v3)} +: 1])});
        end
      endcase
      case (((a3 - 32'hffffffff) ~^ ($unsigned(a3) inside {16'h0, 8'hff})))
        32'($countones(v1)), (v1 ~^ v2): begin
          v1[61:60] = ({1{(& $signed(a1))}} ^ v0);
        end
        v2: begin
          v3 <<= ((a3 < 2'h2) < (a1 * a1));
          v2 = v1;
          v2[41:20] = {3{(a3 ~^ ((16'sh1 - a0) * (32'(i0) - a2)))}};
        end
        (8'h1 && a3), (32'sh80000000 < a0): begin
          v0[6:6] = (3'(((- 2'h0) / (v2 | 2'sh1))) - ($unsigned((32'(i0) | v3)) >= (a0 * ($unsigned(a0) inside {4'hf, 32'h80000000, 4'h0}))));
          v0[5:5] = $signed(32'($countones((- (! a3)))));
        end
        default: begin
          v0 |= 16'h8000;
          {v1, v2} = 32'(i0);
          v2[39:18] = (($signed((v1 << (5'((a2))))) > (- (a2 * 32'(i0)))) ~^ 32'($countones(((32'(i0) ? 32'(i0) : 3'h0) ~^ (- a1)))));
        end
      endcase
    end else begin
      if ((a1 && a3)) begin
        v0[5:1] = 32'(i0);
        v2 ^= ((a3 & 4'h8) + (v2 ~^ v3));
        v3[32:16] = (~ $signed(9'((a0 <= v1))));
      end else begin
        v0 = v1[63:58];
        v0[13:3] = v1;
        v3[15:12] = 8'h80;
      end
      v2++;
      v0 ^= ($signed(a3) & (- a1));
    end
  end
  ov0 <= v0; ov1 <= v1; ov2 <= v2; ov3 <= v3;
 end
endmodule
