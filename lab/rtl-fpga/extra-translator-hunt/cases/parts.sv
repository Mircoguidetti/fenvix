//@ parts_two - clk=2
module parts_two(input logic clk, input logic c, input logic [7:0] a, b, output logic [7:0] x);
  assign x[3:0] = a[3:0] + 4'd5;
  always_comb begin x[7:4] = b[3:0]; if (c) x[7:4] = x[3:0]; end
endmodule
//@ parts_both_in_if - clk=2
module parts_both_in_if(input logic clk, input logic c, input logic [7:0] a, b, output logic [7:0] x);
  assign x[3:0] = a[3:0] + 4'd5;
  always_comb if (c) x[7:4] = x[3:0]; else x[7:4] = b[3:0];
endmodule
//@ parts_written_first - clk=2
module parts_written_first(input logic clk, input logic c, input logic [7:0] a, b, output logic [11:0] x);
  assign x[3:0] = a[3:0] + 4'd5;
  always_comb begin x[7:4] = b[3:0]; x[11:8] = x[3:0] + a[7:4]; end
endmodule
//@ parts_read_first - clk=2
module parts_read_first(input logic clk, input logic c, input logic [7:0] a, b, output logic [11:0] x);
  assign x[3:0] = a[3:0] + 4'd5;
  always_comb begin x[11:8] = x[3:0] + a[7:4]; x[7:4] = b[3:0]; end
endmodule
//@ parts_carry - clk=2
module parts_carry(input logic clk, input logic [7:0] a, b, output logic [7:0] s, output logic o);
  logic [8:0] k;
  assign k[0] = a[0] ^ b[7];
  for (genvar i = 0; i < 8; i++) begin : g
    always_comb begin k[i + 1] = a[i] & b[i]; if (a[i] ^ b[i]) k[i + 1] = k[i]; end
    assign s[i] = a[i] ^ b[i] ^ k[i];
  end
  assign o = k[8];
endmodule
//@ parts_grant - clk=2
module parts_grant(input logic clk, input logic [7:0] a, b, output logic [7:0] g);
  logic [8:0] busy;
  assign busy[0] = b[0];
  for (genvar i = 0; i < 8; i++) begin : p
    always_comb begin busy[i + 1] = 1'b0; g[i] = 1'b0; if (busy[i]) busy[i + 1] = 1'b1; else if (a[i]) begin busy[i + 1] = 1'b1; g[i] = 1'b1; end end
  end
endmodule
//@ parts_struct - clk=2
module parts_struct(input logic clk, input logic c, input logic [7:0] a, b, output logic [11:0] q);
  typedef struct packed { logic [3:0] sum, mid, low; } t;
  t x;
  assign x.low = a[3:0] + 4'd5;
  always_comb begin x.mid = b[4:1]; if (c) x.mid = x.low ^ b[3:0]; end
  assign x.sum = x.mid + x.low;
  assign q = x;
endmodule
//@ parts_unpacked - clk=2
module parts_unpacked(input logic clk, input logic c, input logic [7:0] a, b, output logic [11:0] q);
  logic [3:0] x [0:2];
  assign x[0] = a[3:0] + 4'd5;
  always_comb begin x[1] = b[4:1]; if (c) x[1] = x[0] ^ b[3:0]; end
  assign x[2] = x[1] + x[0];
  assign q = {x[2], x[1], x[0]};
endmodule
//@ parts_instance - clk=2
module parts_add(input logic [3:0] i, output logic [3:0] o); assign o = i + 4'd5; endmodule
module parts_instance(input logic clk, input logic c, input logic [7:0] a, b, output logic [7:0] x);
  parts_add u(.i(a[3:0]), .o(x[3:0]));
  always_comb begin x[7:4] = b[3:0]; if (c) x[7:4] = x[3:0] + 4'd1; end
endmodule
//@ parts_pipeline - clk=2
module parts_pipeline(input logic clk, input logic c, input logic [7:0] a, b, output logic [11:0] q);
  logic [11:0] x;
  assign x[3:0] = q[3:0] + a[3:0];
  always_comb begin x[7:4] = q[7:4]; if (c) x[7:4] = x[3:0] ^ b[3:0]; end
  assign x[11:8] = x[7:4] + x[3:0];
  always_ff @(posedge clk) q <= x;
endmodule
//@ parts_next_state rst_n clk=2
module parts_next_state(input logic clk, input logic rst_n, input logic c, input logic [7:0] a, output logic [7:0] q);
  logic [7:0] n;
  assign n[0] = a[0] ^ q[0];
  always_comb begin n[7:1] = q[7:1]; if (n[0] && c) n[7:1] = q[7:1] + 7'd1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= 0; else q <= n;
endmodule
//@ parts_chain - clk=2
module parts_chain(input logic clk, input logic c, input logic [7:0] a, b, output logic [11:0] x);
  assign x[3:0] = a[3:0] + 4'd5;
  always_comb begin
    x[7:4] = b[4:1];
    if (c) x[7:4] = x[3:0] ^ b[3:0];
  end
  assign x[11:8] = x[7:4] + x[3:0] + a[7:4];
endmodule
//@ parts_chain_output - clk=2
module parts_chain_output(input logic clk, input logic c, input logic [7:0] a, b, output logic [11:0] q);
  logic [11:0] x;
  assign x[3:0] = a[3:0] + 4'd5;
  always_comb begin x[7:4] = b[4:1]; if (c) x[7:4] = x[3:0] ^ b[3:0]; end
  assign x[11:8] = x[7:4] + x[3:0] + a[7:4];
  assign q = x;
endmodule
