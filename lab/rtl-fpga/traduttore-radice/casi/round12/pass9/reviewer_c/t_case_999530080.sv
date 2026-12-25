// piece g_beh
typedef struct packed {logic signed [8:0] a; logic [1:0][2:0] b; logic v;} st_t;
typedef enum logic [1:0] {E0,E1=2,E2=3} en_t;
module case_999530080_u0(input clk, input rst, input [127:0] i0, input [30:0] i1, input [16:0] i2, input [3:0] ix, output logic signed [31:0] or0, output logic [3:0] or1, output logic signed [15:0] or2, output logic signed [64:0] or3, output logic [2:0] or4, output logic [7:0] oa, output logic [31:0] os, output logic [7:0] ow0);
 logic signed [31:0] r0;
 logic [3:0] r1;
 logic signed [15:0] r2;
 logic signed [64:0] r3;
 logic [2:0] r4;
 logic [15:0] t0;
 logic signed [39:0] t1;
 logic [7:0] w0;
 logic signed [7:0] arr[8]; st_t sr;
 function automatic logic signed [16:0] fn(input [39:0] a, input [16:0] b);
  logic [16:0] x; x = a ^ b;
  if (b[0]) return x & 80;
  for (int q=0;q<4;q++) begin x = {x, x[16]}; if (x[0]) continue; x = x ^ q; end
  fn = x; if (a[0]) fn = ~x;
 endfunction
 task automatic tk(input [39:0] a, output [16:0] b); b = ~a; if (a[0]) b = a >> 1; endtask
 always_comb begin
  w0 = i2;
  casez (ix)
   4'b?1?0: begin
    w0 = (sr.a || ix);
    if (r3) begin
     w0[4] = ((sr.a + i2) + (sr.a - r3));
     w0[7:4] = ($countones(i2) - (sr.a | r1));
     w0 = i1[ix[2:0]+12-:13];
    end
   end
   3: begin
    for (int k1=3; k1>0; k1--) begin
     w0 = (ix % 6);
     w0[ix[1:0]+:3] = r2;
    end
    for (int k2=6; k2>0; k2--) begin
     w0 = (12'sh5a5 + (8 || r0));
     if ((sr.a * k2)) break;
     w0[5:5] = $signed({1'b0,r1});
    end
    w0 = {3{r4}};
   end
  endcase
  case (ix[1:0])
   0: begin
    for (int k3=0; k3<5; k3++) begin
     w0 = r2[10];
     w0 = $signed({1'b0,i0});
     w0[ix[1:0]] = (30'(r4) - r4[ix[0:0]]);
     if (ix) continue;
     w0[ix[2:0]] = (sr.a + $countones(int'(sr.a)));
    end
   end
   1: begin
    for (int k4=0; k4<6; k4++) begin
     w0 = (ix / 5);
     w0[5:2] = (r2[ix[0:0]+5-:6] ? (r3 ^ int'(sr.a)) : (r2 & i0));
     w0 = ($countones(16'h7c05) - (ix || 8'hff));
     if (signed'(k4)) continue;
     w0 = ((int'(sr.a) >> ix[1:0]) ? r0[ix[0:0]+0-:1] : 34'sh24e00e2f0);
    end
    w0[ix[2:0]+0-:1] = r3[64];
    case (ix[1:0])
     0: begin
      w0[ix[1:0]] = i0[ix[3:0]];
      w0 = ((r0 ? 7'h78 : r3) + (i0 == i0));
     end
     1: begin
      w0[7] = ((int'(sr.a) - arr[2]) + ~^(sr));
      w0 = ((sr.a * r3) * (8'hff | ix));
     end
     2: begin
      w0[6:6] = ((ix - r3) - 7'(sr.b[ix[0]]));
      w0 = $unsigned(ix[2]);
     end
    endcase
   end
   3: begin
    w0 = {r4,r4};
    w0 = (sr.a * (sr | sr.b[ix[2:0]]));
   end
   default: w0 = {$unsigned(r4),(i0 >> 23)};
  endcase
 end
 always_ff @(posedge clk or posedge rst) begin
  if (rst) begin r0 <= 7; r1 <= 7; sr <= '0; for(int z=0;z<8;z++) arr[z] <= z; end else begin
  t0 = ((r2 inside {5,[5:148],8'd70}) << 11);
  t1 = (30 ? (r4 ^ r0) : (i2 | r0));
   t1 ^= (-1 ^ sr);
   arr[ix[0]] <= ~^((8'hff << ix[1:0]));
   if ((r4 - r3)) sr.a <= (r4 && r3);
   sr.b <= (ix | sr.b[ix[0:0]]);
   sr.v <= (sr.b[6] + r2);
  end
 end
 always_ff @(posedge clk) begin
  if (rst) begin r2 <= 7; r3 <= 6; r4 <= 5; end else begin
   r2 <= (((i2 && i2) ^ (r3 >> ix)) || (22'h24fa7b inside {8,[5:128],8'd199}));
   r3 <= r1;
   r4 <= (ix % 3);
   r4[1] <= r1[1];
  end
 end
 assign or0 = r0;
 assign or1 = r1;
 assign or2 = r2;
 assign or3 = r3;
 assign or4 = r4;
 assign ow0 = w0;
 assign oa = arr[4]; assign os = sr;
endmodule

// piece gy2
module case_999530080_u1(input clk, input clk2, input rst, input [7:0] a, input [7:0] b, input [2:0] i, input e, output [7:0] o0, output [7:0] o1, output [7:0] o2, output logic [7:0] o3, output [7:0] o4);
logic [7:0] v, w, x; logic [7:0] m[4]; logic d, g, l; logic [7:0] y; wire gk;
always @(posedge clk) d <= ~d; assign gk = d;
always @(posedge clk) begin v[3:0] <= (w ^ (w >> i[1:0])); if ((i == 3)) v[{1'b0,i[1:0]}] <= x;  end
always @(posedge clk2) begin v[7:4] <= ((a | a) + (a[2] ? y : {7'd0,v[i]})); if (e) v[7:4] <= ((y | b) >> i[1:0]); v[7:4] <= (a[2] ? (x ^ x) : ({4'd3,w[3:0]} + {4'd0,v[7:4]}));  end
always @(posedge clk) begin if (e) w[6:0] <= x;  end
always @(posedge gk) begin w[7] <= (a[2] ? {4'd3,w[3:0]} : (a >> i[1:0])); w[7] <= ((a[2] ? m[i[1:0]] : {5'd0,i}) | ({7'd0,v[i]} + {5'd0,i}));  end
always @(posedge clk2) begin if (w[7]) m[0] <= ((e ? y : x) ^ y); else m[0] <= {5'd0,i};  end
always @(posedge clk2) begin for (int n = 0, q = i; n < 2; n++) begin if (n == 0 || v[1]) m[{1'b1,i[0]}] <= a; q = q + 1; end if (i[0]) m[{1'b1,i[0]}] <= {4'd0,v[7:4]};  end
always_comb o3 = v ^ m[1];
always_latch if (d) x = (b | b);
always_latch if (!clk) y = x;
assign o0 = v; assign o1 = w ^ y; assign o2 = m[i[1:0]]; assign o4 = m[0] ^ m[1] ^ m[2] ^ m[3] ^ x;
endmodule

module case_999530080(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [31:0] o_w0_or0, output [3:0] o_w0_or1, output [15:0] o_w0_or2, output [64:0] o_w0_or3, output [2:0] o_w0_or4, output [7:0] o_w0_oa, output [31:0] o_w0_os, output [7:0] o_w0_ow0, output [7:0] o_w1_o0, output [7:0] o_w1_o1, output [7:0] o_w1_o2, output [7:0] o_w1_o3, output [7:0] o_w1_o4);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk | ~open2;
  wire [23:0] bus0 = {d, e};
  wire [31:0] w0_or0;
  wire [3:0] w0_or1;
  wire [15:0] w0_or2;
  wire [64:0] w0_or3;
  wire [2:0] w0_or4;
  wire [7:0] w0_oa;
  wire [31:0] w0_os;
  wire [7:0] w0_ow0;
  case_999530080_u0 u0(.clk(clk2), .rst(~rst_n), .i0(bus0[23:0]), .i1(bus0[23:0]), .i2(bus0[22:6]), .ix(bus0[3:0]), .or0(w0_or0), .or1(w0_or1), .or2(w0_or2), .or3(w0_or3), .or4(w0_or4), .oa(w0_oa), .os(w0_os), .ow0(w0_ow0));
  wire [191:0] bus1 = {w0_or0, w0_or1, w0_or2, w0_or3, w0_or4, w0_oa, w0_os, w0_ow0, bus0};
  wire [7:0] w1_o0;
  wire [7:0] w1_o1;
  wire [7:0] w1_o2;
  wire [7:0] w1_o3;
  wire [7:0] w1_o4;
  case_999530080_u1 u1(.clk(clk), .clk2(half), .rst(~rst_n), .a(bus1[71:64] ^ {d, e}), .b(bus1[35:28]), .i(bus1[71:69] ^ {d, e}), .e(bus1[15:15] ^ {d, e}), .o0(w1_o0), .o1(w1_o1), .o2(w1_o2), .o3(w1_o3), .o4(w1_o4));
  assign o_w0_or0 = w0_or0;
  assign o_w0_or1 = w0_or1;
  assign o_w0_or2 = w0_or2;
  assign o_w0_or3 = w0_or3;
  assign o_w0_or4 = w0_or4;
  assign o_w0_oa = w0_oa;
  assign o_w0_os = w0_os;
  assign o_w0_ow0 = w0_ow0;
  assign o_w1_o0 = w1_o0;
  assign o_w1_o1 = w1_o1;
  assign o_w1_o2 = w1_o2;
  assign o_w1_o3 = w1_o3;
  assign o_w1_o4 = w1_o4;
endmodule
