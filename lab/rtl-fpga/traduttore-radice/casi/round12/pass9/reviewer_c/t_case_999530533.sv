// piece g_beh
typedef struct packed {logic signed [8:0] a; logic [3:0][2:0] b; logic v;} st_t;
typedef enum logic [1:0] {E0,E1=2,E2=3} en_t;
module case_999530533_u0(input clk, input rst, input signed [64:0] i0, input [30:0] i1, input [39:0] i2, input [1:0] ix, output logic [16:0] or0, output logic [31:0] or1, output logic [16:0] or2, output logic [62:0] or3, output logic [31:0] or4, output logic [31:0] oa, output logic [31:0] os, output logic [16:0] ow0);
 logic [16:0] r0;
 logic [31:0] r1;
 logic [16:0] r2;
 logic [62:0] r3;
 logic [31:0] r4;
 logic signed [39:0] t0;
 logic [39:0] t1;
 logic [1:0] t2;
 logic [16:0] w0;
 logic [31:0] arr[8]; st_t sr;
 function automatic logic [47:0] fn(input signed [2:0] a, input [4:0] b);
  logic [47:0] x; x = a - b;
  if (b[0]) return x & 5;
  for (int q=0;q<5;q++) begin x = {x, x[47]}; if (x[0]) continue; x = x ^ q; end
  fn = x; if (a[0]) fn = ~x;
 endfunction
 task automatic tk(input [2:0] a, output [4:0] b); b = ~a; if (a[0]) b = a >> 1; endtask
 assign w0 = (ix % 2);
 always_ff @(negedge clk or posedge rst) begin
  if (rst) begin r0 <= 1; r1 <= 0; r2 <= 4; r3 <= 8; r4 <= 2; sr <= '0; for(int z=0;z<8;z++) arr[z] <= z; end else begin
  t0 = i0[18];
  t1 = signed'((13'h1e2d || r1));
  t2 = $signed((sr.a - 8'hff));
   if ((23 || ix)) begin
    if ((sr * t0)) begin
     if (arr[ix[0]]) begin
      r2 <= ((ix / 8) & i2);
      r1 <= ((sr ^ t0) ^ (r3 ? w0 : r4));
      arr[ix[0:0]] <= r2[ix[0:0]];
     end
     if (t0) begin
      r0[ix[0:0]+:7] <= 24'((8'hff <<< ix[1:0]));
     end
     tk((t1 + r2), t1);
    end
    for (int k1=0; k1<2; k1++) begin
     if ((i1 * ix)) begin
      r2[9] <= (r0[14] + (ix + i0));
     end
     {r0,r3} <= (sr.a - i2);
     if ((r3 | i0)) break;
     arr[ix[0:0]] <= 1'(signed'(t1));
    end
   end else begin
    priority case (ix[1:0])
     0: begin
      tk((ix % 3), t0);
      r1 <= ((int'(sr.a) * sr) - (sr.a + int'(sr.a)));
     end
     default: r1[ix[0:0]+:7] <= ((8'hff << ix[1:0]) - r3[42:32]);
    endcase
    if (fn(t0,r2)) begin
     unique case (ix[1:0])
      2: begin
       r3[50:22] <= (signed'(ix) || $unsigned(w0));
       r1 <= (r2 || i0);
      end
      default: r0 <= |((i1 - i1));
     endcase
    end
   end
   {r4,r3} <= ((i0 & t1) * ix[ix[0:0]]);
   arr[4] <= ($unsigned(r0) & i1);
   if (sr) sr.a <= $signed({1'b0,r4});
   sr.b <= &(ix);
   sr.v <= (sr.a - r2);
  end
 end
 assign or0 = r0;
 assign or1 = r1;
 assign or2 = r2;
 assign or3 = r3;
 assign or4 = r4;
 assign ow0 = w0;
 assign oa = arr[ix[1:0]]; assign os = sr;
endmodule

// piece gcase
module case_999530533_u1(input clk, input hi, input [5:0] k, input [7:0] a, output [7:0] o);
  wire [31:0] s; assign s = {32{1'b0}} | (32'(k) << 11) | (hi ? 32'hd363f32b & ~(32'd63 << 11) : 32'd0);
  logic [7:0] q0;
  always_ff @(posedge clk) case (s) inside  32'b00000000000000010101000000000000, 32'b00000000000000000011100000000000: q0<= 8'h32; 32'b01010110100000011010111100010111: q0<= '1; 32'b00zz0000000?000010111?0zz0z0?000, 32'b00?0000000z00z?1010z0z00z0000?00, 32'b00000000000000011101000000000000, [32'd28672:32'd106496]: q0<= 8'h4; 32'b11010010110111001001011111011100, 32'b0000000z?0?00z0z0000z000zz0?00zz, [32'd43008:32'd57344]: q0<= 8'h7d; 32'b000000z00?z0?z0001?01z00z?000000, 32'b00000000000000000111000000000000, 32'b00000000000000000100100000000000, [32'd43008:32'd90112]: q0<= 8'hf8; 32'b000z?0?000000000z00z000?000z0000: q0<= 8'h81; 32'b00z0111010??00z01z1?0010000z1000, 32'b01z01110?1?110001?11010?1101z0zz, [32'd12288:32'd57344]: q0<= 8'h43; 32'b00000000000000010100000000000000, 32'b00000000000000010010100000000000, 32'bz00?00zz00000001000010z0z0?00000: q0<= 8'h4e; 32'b00000000000000011110000000000000, 32'b00000000000000010100000000000000, 32'b00000000000000010000100000000000: q0<= (a + 8'd2); default: q0<= 8'he2; endcase
  assign o = {q0};
endmodule

module case_999530533(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [16:0] o_w0_or0, output [31:0] o_w0_or1, output [16:0] o_w0_or2, output [62:0] o_w0_or3, output [31:0] o_w0_or4, output [31:0] o_w0_oa, output [31:0] o_w0_os, output [16:0] o_w0_ow0, output [7:0] o_w1_o);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk & open2;
  wire [23:0] bus0 = {d, e};
  wire [16:0] w0_or0;
  wire [31:0] w0_or1;
  wire [16:0] w0_or2;
  wire [62:0] w0_or3;
  wire [31:0] w0_or4;
  wire [31:0] w0_oa;
  wire [31:0] w0_os;
  wire [16:0] w0_ow0;
  case_999530533_u0 u0(.clk(half), .rst(~rst_n), .i0(bus0[23:0]), .i1(bus0[23:0]), .i2(bus0[23:0]), .ix(bus0[23:22]), .or0(w0_or0), .or1(w0_or1), .or2(w0_or2), .or3(w0_or3), .or4(w0_or4), .oa(w0_oa), .os(w0_os), .ow0(w0_ow0));
  wire [265:0] bus1 = {w0_or0, w0_or1, w0_or2, w0_or3, w0_or4, w0_oa, w0_os, w0_ow0, bus0};
  wire [7:0] w1_o;
  case_999530533_u1 u1(.clk(half), .hi(bus1[59:59]), .k(bus1[26:21]), .a(bus1[258:251]), .o(w1_o));
  wire some1 = w1_o[0];
  assign o_w0_or0 = w0_or0;
  assign o_w0_or1 = w0_or1;
  assign o_w0_or2 = w0_or2;
  assign o_w0_or3 = w0_or3;
  assign o_w0_or4 = w0_or4;
  assign o_w0_oa = w0_oa;
  assign o_w0_os = w0_os;
  assign o_w0_ow0 = w0_ow0;
  assign o_w1_o = w1_o;
endmodule
