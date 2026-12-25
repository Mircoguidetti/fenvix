module t(input clk, input rst_n, input [31:0] ins, input v, output logic [31:0] res, output logic [4:0] rd, output logic wen, trap, output logic [31:0] pc);
  typedef enum logic [6:0] {LUI=7'h37, AUIPC=7'h17, JAL=7'h6f, JALR=7'h67, BR=7'h63, OPI=7'h13, OP=7'h33} opc_e; opc_e o; assign o = opc_e'(ins[6:0]);
  logic [31:0] x[31:1]; wire [31:0] a = ins[19:15] == 0 ? 0 : x[ins[19:15]], b = ins[24:20] == 0 ? 0 : x[ins[24:20]]; logic [31:0] npc, r, b2; logic w, tk, ill;
  wire signed [31:0] ii = $signed(ins[31:20]), bi = $signed({ins[31], ins[7], ins[30:25], ins[11:8], 1'b0}), ji = $signed({ins[31], ins[19:12], ins[20], ins[30:21], 1'b0});
  always_comb begin r = 'x; w = 0; ill = 0; npc = pc + 4; tk = 0; b2 = o == OP ? b : ii; unique case (o) LUI: {w, r} = {1'b1, ins[31:12], 12'b0}; AUIPC: {w, r} = {1'b1, pc + {ins[31:12], 12'b0}}; JAL: begin w = 1; r = pc + 4; npc = pc + ji; end JALR: begin w = 1; r = pc + 4; npc = (a + ii) & ~32'd1; end
    BR: begin case (ins[14:12]) inside [3'd0:3'd1]: tk = a == b; [3'd4:3'd5]: tk = $signed(a) < $signed(b); 6, 7: tk = a < b; default: ill = 1; endcase if (tk ^ ins[12]) npc = pc + bi; end
    OPI, OP: begin w = 1; case (ins[14:12]) 0: r = a + ((o == OP && ins[30]) ? -b2 : b2); 1: r = a << b2[4:0]; 2: r = {31'b0, $signed(a) < $signed(b2)}; 3: r = {31'b0, a < b2}; 4: r = a ^ b2; 5: r = ins[30] ? $signed(a) >>> b2[4:0] : a >> b2[4:0]; 6: r = a | b2; 7: r = a & b2; endcase end default: ill = 1; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin pc <= 32'h80; trap <= 0; wen <= 0; end else if (v) begin pc <= ill ? pc : npc; trap <= ill; wen <= w & |ins[11:7]; rd <= ins[11:7]; res <= r; if (w & |ins[11:7]) x[ins[11:7]] <= r; end
endmodule
