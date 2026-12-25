package pa; localparam int N = 3; typedef enum logic [1:0] {IDLE, RUN = 2, END} st; function automatic logic [7:0] f(input logic [7:0] x); return x * N; endfunction logic [3:0] shared_unused = 4'd6; endpackage
package pb; import pa::*; export pa::*; localparam int M = N + 4; endpackage
module pk_import(input clk, input [7:0] x, output logic [7:0] y, output logic [1:0] s); import pb::*; pa::st q; always_ff @(posedge clk) begin y <= pa::f(x) + 8'(M); case (q) pa::IDLE: q <= pa::RUN; pa::RUN: if (x[0]) q <= pa::END; default: q <= pa::IDLE; endcase end assign s = q; endmodule
