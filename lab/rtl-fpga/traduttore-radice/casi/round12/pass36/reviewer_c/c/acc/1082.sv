module t(
  input logic clk,
  input logic rst_n,
  input logic te,
  input logic iv0,
  input logic signed [71:0] in0,
  input logic iv1,
  input logic [23:0] in1,
  input logic iv2,
  input logic [7:0] in2,
  input logic en0,
  input logic en1,
  input logic en2,
  input logic [15:0] cfg,
  output logic ov0,
  output logic [71:0] od0,
  output logic ov1,
  output logic [6:0] od1,
  output logic ov2,
  output logic [23:0] od2,
  output logic ov3,
  output logic [23:0] od3);
  typedef enum logic [2:0] {I0=3, L0=5, X0=0, D0=6} st0_t; st0_t cs0, ns0; logic [3:0] ct0; logic go0; always_comb begin ns0 = cs0; go0 = 1'b0; priority case (cs0) I0: if (iv0) ns0 = L0; L0: ns0 = en2 ? X0 : L0; X0: begin go0 = 1; if (ct0 == cfg[3:0]) ns0 = D0; end D0: ns0 = I0; default: ns0 = I0; endcase end always @(posedge clk) if (~rst_n) cs0 <= I0; else begin cs0 <= ns0; end always @(posedge clk) if (cs0 == I0) ct0 <= 0; else if (go0) ct0 <= ct0 + 1; logic [71:0] fd0; always @(posedge clk) if (cs0 inside {I0, L0}) fd0 <= in0; else if (go0) fd0 <= {fd0[0], fd0} >> 1;
  wire signed [23:0] x1 = in1; logic signed [6:0] y1; wire [4:0] sh1 = cfg[7:3];
  wire signed [23:0] z1 = (x1 + (sh1 == 0 ? 0 : (24'sd1 <<< (sh1 - 1)))) >>> sh1; assign y1 = (&z1[23:6] | ~|z1[23:6]) ? z1[6:0] : {z1[23], {6{~z1[23]}}};
  logic signed [7:0] a2 [3]; logic signed [7:0] b2 [3]; logic signed [19:0] ac2 [3]; logic signed [23:0] s2;
  for (genvar g=0;g<3;g++) begin : mac2 assign a2[g] = fd0[(g*8) % 65 +: 8]; assign b2[g] = cfg[g%8 +: 8]; always @(posedge clk) begin ac2[g] <= cfg[15] ? '0 : ac2[g] + (a2[g] * b2[g]); if (!rst_n) ac2[g] <= '1; end end
  assign s2 = ac2[0] + ac2[1] + ac2[2];
  assign ov0 = go0; assign od0 = fd0;
  assign ov1 = iv1; assign od1 = y1;
  assign ov2 = (|s2[1:0]); assign od2 = s2;
  assign ov3 = (|s2[1:0]); assign od3 = s2;
endmodule
