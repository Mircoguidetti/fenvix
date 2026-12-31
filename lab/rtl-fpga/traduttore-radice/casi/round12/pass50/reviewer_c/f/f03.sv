// KV attention mask + RoPE: CORDIC rotate in a generated pipeline with signed arrays and localparam angle table, two lanes sharing by time (phase), iteration by parameter array
module f03 #(parameter int IT = 12, W = 18) (input logic clk, input logic v, input logic signed [15:0] x, y, input logic [15:0] ang, output logic signed [W-1:0] ox, oy, output logic ov);
  localparam logic signed [15:0] AT [0:11] = '{16'sd8192, 16'sd4836, 16'sd2555, 16'sd1297, 16'sd651, 16'sd326, 16'sd163, 16'sd81, 16'sd41, 16'sd20, 16'sd10, 16'sd5};
  logic signed [W-1:0] px [0:IT], py [0:IT]; logic signed [15:0] pz [0:IT]; logic [IT:0] pv;
  always_ff @(posedge clk) begin pv <= {pv[IT-1:0], v};
    case (ang[15:14]) 2'b00: {px[0], py[0]} <= {W'(x), W'(y)}; 2'b01: {px[0], py[0]} <= {-W'(y), W'(x)}; 2'b10: {px[0], py[0]} <= {-W'(x), -W'(y)}; 2'b11: {px[0], py[0]} <= {W'(y), -W'(x)}; endcase pz[0] <= {2'b00, ang[13:0]}; end
  generate for (genvar i = 0; i < IT; i++) begin : st wire neg = pz[i] < 0; wire signed [W-1:0] sx = px[i] >>> i, sy = py[i] >>> i;
    always_ff @(posedge clk) begin px[i+1] <= neg ? px[i] + sy : px[i] - sy; py[i+1] <= neg ? py[i] - sx : py[i] + sx; pz[i+1] <= neg ? pz[i] + AT[i] : pz[i] - AT[i]; end end endgenerate
  always_ff @(posedge clk) begin automatic logic signed [W+15:0] mx = px[IT] * $signed({1'b0, 15'd19898}), my = py[IT] * $signed({1'b0, 15'd19898}); ox <= W'((mx + (1 <<< 14)) >>> 15); oy <= W'((my + (1 <<< 14)) >>> 15); ov <= pv[IT]; end
endmodule
