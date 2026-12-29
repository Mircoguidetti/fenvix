module case_400700003(input clk, input logic [32:0] a0, input logic [4:0] a1, input logic signed [129:0] a2, input logic [129:0] a3, output logic signed [4:0] ov0, output logic signed [3:0] ov1, output logic [4:0] ov2, output logic [7:0] ov3, output logic signed [6:0] ov4);
 logic signed [4:0] v0; logic signed [3:0] v1; logic [4:0] v2; logic [7:0] v3; logic signed [6:0] v4;
 always_ff @(posedge clk) begin
  v0 = a0;
  v1 = a1;
  v2 = a2;
  v3 = a3;
  v4 = a0;
  for (int i0 = 0; i0 < 3; i0++) begin
    v3--;
    if ({1{16'h1f64}}) break;
    case ({3{(32'(i0) ~^ 32'(i0))}})
      {a3}: begin
        v3 = $signed((((v4 || a3) | (v3 / (a0 | 2'sh1))) >= 2'h0));
      end
      32'(i0), $signed(a0): begin
        {v1, v3} = (32'($countones(((v2 - v0) % ((a2 !== 16'h1) | 2'sh1)))) % ({3{(v2[4:2] ^ (- a1))}} | 2'sh1));
      end
      default: begin
        v1 = v0;
        v0--;
        v4 = $signed(v3[7:7]);
      end
    endcase
    v4 = (~ (((32'(i0) <<< (1'((v0)))) & ($unsigned(8'h80) inside {32'sh0})) || ((+ a1) ^ a1)));
  end
  if (8'h1) begin
    case (a0)
      (v1 ~^ a1): begin
        v2++;
        v4 = $signed(a0);
      end
      a3, 32'($countones(v1)): begin
        v2[4:1] = 32'($countones(((a3 > (v4 >>> (3'((v3))))) * (a3 % ((16'hc2a3 | v2) | 2'sh1)))));
      end
      default: begin
        v4 = ({2{v3}} | ($signed($signed(v3)) ~^ {2{(a1 & 4'hf)}}));
        v2 = $signed(v3[6:3]);
        {v4, v2} = ((~ ($unsigned((8'sh1 > v1)) inside {16'h647d})) % (4'h1 | 2'sh1));
      end
    endcase
    v1[2:2] = (+ $signed({2{(a0 & a3)}}));
  end else begin
    v1 = {2{32'h80000000}};
    case (($signed(a0) ? (2'h0 - 8'hbd) : 32'($countones(v4))))
      (v3 * v2), a3[{3'(a0)} +: 5]: begin
        v1 += (~| $signed(a3));
        v3 += ({v1, v0, v1} + (v2 / (v2 | 2'sh1)));
        if (($unsigned((a1 & v3)) || a3[124:32])) begin
          v2 = (~ (a1[4:2] < (v0 ? v1[2:0] : 32'($countones(v1)))));
          {v3, v2} = v1;
          v0 &= ((4'h1 ? v1 : v2) >>> (3'((a1))));
        end else begin
          v0 = 32'($countones($signed((- (a3 ^ v3)))));
        end
      end
      default: begin
        v3--;
        v1[1:0] = 32'($countones($signed(3'((8'sh0 + a2)))));
        {v3, v2} = {(($unsigned((v4 < a3)) inside {2'h1, 16'h0, 3'h7}) && a1), a3, (+ v2[2:1])};
      end
    endcase
  end
  case (((v2 < a0) % (a0 | 2'sh1)))
    (v1 ? 2'h1 : v3), (v4 >>> (1'((16'shfdb4)))): begin
      v4 = ((- ((v1 >>> (2'((8'shff)))) ~^ 33'(4'h8))) % (v1 | 2'sh1));
    end
    default: begin
      if ($unsigned(((v0 >>> (3'((v1)))) ? (v0 >= a3) : (32'hce0645c2 + a1)))) begin
        v4[5:5] = $signed(32'($countones($signed((v3 ^ v0)))));
      end else begin
        if (((v1 + (v0 + v0)) >>> (2'((1'h1))))) begin
          v0[4:3] = $signed(v2);
          v1++;
        end
      end
      v3--;
      if (a1) begin
        {v2, v1} = (v4 >= a3);
        v4 = (({(v3 % (a2 | 2'sh1)), (a0 & a1)} - v4) < (((32'h1 * v2) * (~ 8'shff)) / ((v2 % (9'(16'sh1) | 2'sh1)) | 2'sh1)));
        v4 = 32'($countones((a0[{3'(v4)} +: 8] >>> (4'((v0))))));
      end else begin
        v1[3:3] = ((((v1 / (a3 | 2'sh1)) & (4'hf ? v0 : 32'hffffffff)) < (~ (a1 & a3))) / ($signed((a2 >= (a0 ~^ v0))) | 2'sh1));
      end
    end
  endcase
  v0 = a1;
  v2 = v4;
  case (a3)
    $signed(v0), v4[5:2]: begin
      v4[2:1] = 1'(a1);
    end
    default: begin
      if (((v4[3:3] ^ a0) / ($signed((a2 ? a1 : v3)) | 2'sh1))) begin
        v0[2:0] = 4'h0;
        v2[3:3] = ((($unsigned({v4, a1}) inside {16'sh8000, 8'h1}) != {3{(v0 >>> (3'((v3))))}}) ? v3 : {($unsigned(v1) >>> (4'((a1)))), a2[129:62], $signed(a1)});
        v3 = (~| {{3{(- a3)}}, {3{(~ v1)}}, ((v3 / (v0 | 2'sh1)) >>> (2'((a0))))});
      end else begin
        v1 = ($signed(32'($countones(a0))) ? ($signed((32'h1 / (a0 | 2'sh1))) | v4[5:5]) : a3);
        v4 = (- (- (v0[4:0] >= v4)));
        v3[7:6] = a0;
      end
      case (v2)
        (a2 - 4'hc): begin
          v2[4:2] = ((| ({a2, v2, v4} ? a0 : v1[2:0])) & v1);
          if ((3'((v2 ~^ v2)) < ((v1 >>> (3'((a0)))) && a1))) begin
            v2[3:3] = ($unsigned(((32'($countones(32'shffffffff)) ~^ a2) & ({1{a2}} | $signed(a1)))) inside {8'sh0, 8'sh1});
          end else begin
            v1[2:2] = $unsigned(8'hc8);
            v0[4:4] = $signed((((v1 || v3) === 32'($countones(a0))) | ($unsigned(($unsigned(v4) inside {16'shffff, 3'h0})) inside {32'h80000000, 32'sh1})));
          end
          v1 = $signed((((a3 << (6'((a2)))) | (a1 !== a2)) >>> (1'((v4)))));
        end
        (3'sh0 ? a1 : 2'sh3): begin
          v2[3:3] = ($signed(v3) / ($signed(({v4} && (v2 - a2))) | 2'sh1));
          v2 = $unsigned(a2);
        end
        default: begin
          if (((- (v2 ~^ a0)) ~^ ($unsigned(3'h1) >>> (4'((v0)))))) begin
            v0 = ($unsigned(v2[1:0]) / ({(16'(v2) + (- v1)), ($unsigned((a2 >= v3)) inside {32'h80000000}), (v1 - 1'sh1)} | 2'sh1));
            v4[6:3] = (4'h1 <<< (4'((v2))));
            v0[4:0] = 32'($countones({((v0 % (v4 | 2'sh1)) | a2)}));
          end
          v3[7:5] = 8'sh1;
          v1[2:1] = ((~ (9'(v4) | v3)) & ($unsigned(a0) inside {32'hbc536a, 16'h8000, 32'h80000000}));
        end
      endcase
      v0 >>= 16'h0;
    end
  endcase
  for (int i0 = 3; i0 >= 0; i0--) begin
    if ((v0[3:0] * ($unsigned(a3) inside {16'sh8000}))) break;
    for (int i1 = 2; i1 >= 0; i1--) begin
      v4[6:4] = ($unsigned(a3) inside {8'h1, 3'h7, 32'h1});
      v2 = {2{a1}};
    end
  end
  ov0 <= v0; ov1 <= v1; ov2 <= v2; ov3 <= v3; ov4 <= v4;
 end
endmodule
