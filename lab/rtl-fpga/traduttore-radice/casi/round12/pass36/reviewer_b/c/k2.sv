package pk; typedef struct packed { logic last; logic [3:0] id; logic [15:0] data; } bt; typedef enum logic [1:0] {IDLE, RUN, DRAIN} s_t;
 parameter int LUT [8] = '{1,2,4,8,16,32,64,128}; function automatic int unsigned clog(int unsigned v); for (clog=0; v>0; clog++) v>>=1; endfunction endpackage
interface strm #(type T=logic)(input logic clk, rst_n); logic valid, ready; T data; modport src(output valid, data, input ready); modport dst(input valid, data, output ready); endinterface
module skid import pk::*; (strm.dst i, strm.src o); bt b; logic f; assign i.ready = !f; assign o.valid = i.valid | f; assign o.data = f ? b : i.data;
 always_ff @(posedge i.clk or negedge i.rst_n) if (!i.rst_n) f <= 0; else if (i.valid && i.ready && !o.ready) begin f <= 1; b <= i.data; end else if (o.ready) f <= 0; endmodule
module k2 import pk::*; (input clk, rst_n, input v, input bt d, input r, output ov, ir, output bt od, output logic [4:0] n, output s_t st);
 strm #(bt) s[3] (clk, rst_n); assign s[0].valid=v; assign s[0].data=d; assign ir=s[0].ready; assign ov=s[2].valid; assign od=s[2].data; assign s[2].ready=r;
 for (genvar i=0;i<2;i++) begin : g skid u(.i(s[i]), .o(s[i+1])); end
 assign n = clog(d.data) + LUT[d.id[2:0]];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) st <= IDLE; else unique case (st) IDLE: if (v) st <= RUN; RUN: if (d.last && v && ir) st <= DRAIN; DRAIN: if (!ov) st <= IDLE; endcase
endmodule
