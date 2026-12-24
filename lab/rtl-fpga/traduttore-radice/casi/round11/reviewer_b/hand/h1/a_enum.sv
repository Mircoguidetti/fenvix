//C clk=2
module a_enum(input clk, input rst_n, input [1:0] go, output logic [2:0] s, output logic [2:0] n, output logic last);
 typedef enum logic [2:0] {IDLE=1, RUN=3, WAIT=4, DONE=6} st_t; st_t st;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) st <= IDLE; else case (go) 0: st <= st.next(); 1: st <= st.prev(2); 2: st <= st.first(); default: st <= st; endcase
 assign s = st; assign n = st.next(); assign last = st == st.last();
endmodule
