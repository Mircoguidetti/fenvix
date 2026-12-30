module r1 (input logic ca, cb, input logic we, wb, input logic [6:0] a, b, input logic [71:0] d, input logic [6:0] sh, output logic [71:0] q, output logic [7:0] p, output logic [71:0] z);
  logic [71:0] m [100]; logic [7:0] t [0:79];
  always_ff @(posedge ca) begin if (we) m[a] <= d; q <= m[b]; end
  always_ff @(posedge cb) begin if (wb) begin t[a] <= d[7:0]; if (b < 80) t[b][sh[2:0]] <= 1'b1; end p <= t[b + 1]; end
  assign z = m[a] >> sh;
endmodule
