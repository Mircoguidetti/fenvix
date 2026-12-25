package pk; typedef struct packed {logic v; logic [3:0] id; logic [7:0] d;} it; function automatic logic [7:0] crc8(input logic [7:0] c, d); crc8 = c ^ d; repeat (8) crc8 = crc8[7] ? (crc8 << 1) ^ 8'h07 : crc8 << 1; endfunction endpackage
module sk import pk::*; (input clk, rst_n, input it i, output logic ir, output it o, input or_);
 it sb; logic full; assign ir = ~full; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin full <= 0; o <= '0; sb <= '0; end
 else begin if (or_ | ~o.v) begin if (full) begin o <= sb; full <= 0; end else o <= i; end else if (i.v & ir) begin sb <= i; full <= 1; end end
endmodule
module m1 import pk::*; (input clk, rst_n, input it i[2], input [1:0] rdy, output [1:0] ir, output it o[2], output logic [7:0] c[2]);
 for (genvar g=0;g<2;g++) begin : ch it w; wire wr; sk a(.clk, .rst_n, .i(i[g]), .ir(ir[g]), .o(w), .or_(wr)); sk b(.clk, .rst_n, .i(w), .ir(wr), .o(o[g]), .or_(rdy[g])); always_ff @(posedge clk or negedge rst_n) if (!rst_n) c[g] <= '1; else if (o[g].v & rdy[g]) c[g] <= crc8(c[g], o[g].d); end
endmodule
