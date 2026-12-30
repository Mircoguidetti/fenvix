module a06 (input logic clk, rst_n, input logic req, input logic [2:0] n, output logic [2:0] st, output logic done); // self timed counter with `int` state and `return` in a task
int cnt; task automatic step(input int by, output logic z); z = 0; if (cnt == 0) begin z = 1; return; end cnt <= cnt - by > 0 ? cnt - by : 0; endtask
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin cnt <= 0; done <= 0; end else begin automatic logic z; if (req) begin cnt <= int'(n) * 3; done <= 0; end else begin step(2, z); done <= z; end end assign st = cnt[2:0]; endmodule
