typedef struct { logic [7:0] data; logic valid; } beat_t;
module stage_ff(input logic clk, input beat_t i, output beat_t o);
  always_ff @(posedge clk) o <= i;
endmodule
module t(input logic clk, input logic [7:0] data, input logic valid, output logic [7:0] q, output logic [3:0] n);
  beat_t s [0:3];
  beat_t head;
  logic [3:0] count = 0;
  always_comb begin head.data = data; head.valid = valid; end
  assign s[0] = head;
  for (genvar i = 0; i < 3; i++) stage_ff u(.clk, .i(s[i]), .o(s[i+1]));
  always_ff @(posedge clk) if (s[3].valid) count <= count + 1;
  assign q = s[3].data;
  assign n = count;
endmodule
