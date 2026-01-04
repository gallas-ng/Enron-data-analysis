library(shiny)
library(dplyr)
library(ggplot2)
library(lubridate)

ui <- fluidPage(
  
  titlePanel("Enron Email Communication Explorer (1999–2002)"),
  
  tabsetPanel(
    
    # ---------------- OVERVIEW ----------------
    tabPanel(
      "Overview",
      fluidRow(
        column(
          8,
          h3("Context"),
          p("This application explores internal email communications among Enron employees between 1999 and 2002, a period covering the company's rapid growth and subsequent collapse."),
          p("The analysis focuses on communication activity, hierarchical roles, temporal dynamics, and textual content of emails.")
        ),
        column(
          4,
          h3("Key Figures"),
          tableOutput("kpiTable")
        )
      ),
      hr(),
      fluidRow(
        column(
          12,
          h3("Global Email Activity Over Time"),
          plotOutput("overviewTimePlot", height = "300px")
        )
      )
    ),
    
    # ---------------- ACTIVITY ----------------
    tabPanel(
      "Employee Activity Explorer",
      sidebarLayout(
        sidebarPanel(
          selectInput("status_sel", "Employee status:",
                      choices = unique(activity_balance$status),
                      selected = unique(activity_balance$status)[1]),
          sliderInput("top_n", "Number of employees:",
                      min = 5, max = 30, value = 10)
        ),
        mainPanel(
          plotOutput("activityBarPlot"),
          hr(),
          plotOutput("sentReceivedPlot")
        )
      )
    ),
    
    # ---------------- TEMPORAL ----------------
    tabPanel(
      "Temporal Dynamics Explorer",
      sidebarLayout(
        sidebarPanel(
          checkboxGroupInput(
            "role_sel",
            "Select roles:",
            choices = unique(monthly_by_role$status),
            selected = unique(monthly_by_role$status)
          ),
          sliderInput(
            "year_range",
            "Year range:",
            min = 1999, max = 2002,
            value = c(1999, 2002),
            step = 1
          )
        ),
        mainPanel(
          plotOutput("roleTimePlot"),
          hr(),
          plotOutput("crisisZoomPlot")
        )
      )
    ),
    
    # ---------------- CONTENT ----------------
    tabPanel(
      "Content Explorer",
      sidebarLayout(
        sidebarPanel(
          selectInput(
            "content_role",
            "Employee status:",
            choices = unique(email_words$status)
          ),
          sliderInput(
            "n_words",
            "Top words:",
            min = 5, max = 40, value = 15
          )
        ),
        mainPanel(
          plotOutput("wordFreqPlot"),
          hr(),
          tableOutput("wordTable")
        )
      )
    )
  )
)


server <- function(input, output) {
  
  output$kpiTable <- renderTable({
    data.frame(
      Metric = c(
        "Total emails",
        "Internal emails",
        "Employees involved",
        "Time span"
      ),
      Value = c(
        nrow(message_clean),
        nrow(internal_emails),
        n_distinct(employee_email_long$eid),
        "1999–2002"
      )
    )
  })
  
  output$overviewTimePlot <- renderPlot({
    ggplot(monthly_volume, aes(x = year_month, y = n_messages)) +
      geom_line() +
      geom_vline(data = event_dates,
                 aes(xintercept = date),
                 linetype = "dashed", color = "red") +
      geom_text(data = event_dates,
                aes(x = date, y = max(monthly_volume$n_messages)*0.55, label = event),
                angle = 80, vjust = -0.5, hjust = 0) +
      labs(
        x = "Time",
        y = "Emails sent",
        title = "Overall Internal Email Activity"
      ) +
      theme_minimal()
  })
  
  output$activityBarPlot <- renderPlot({
    activity_balance %>%
      filter(status == input$status_sel) %>%
      slice_max(total_activity, n = input$top_n) %>%
      ggplot(aes(x = reorder(employee_id, total_activity),
                 y = total_activity)) +
      geom_col(fill = "steelblue") +
      coord_flip() +
      labs(
        title = "Most Active Employees",
        x = "Employee",
        y = "Total emails"
      ) +
      theme_minimal()
  })
  
  output$sentReceivedPlot <- renderPlot({
    activity_balance %>%
      filter(status == input$status_sel) %>%
      slice_max(total_activity, n = input$top_n) %>%
      pivot_longer(
        cols = c(emails_sent, emails_received),
        names_to = "type",
        values_to = "count"
      ) %>%
      ggplot(aes(x = reorder(employee_id, count),
                 y = count, fill = type)) +
      geom_col(position = "dodge") +
      coord_flip() +
      labs(
        title = "Sent vs Received Emails",
        x = "Employee",
        y = "Count"
      ) +
      theme_minimal()
  })
  
  output$roleTimePlot <- renderPlot({
    monthly_by_role %>%
      filter(
        status %in% input$role_sel,
        year(year_month) >= input$year_range[1],
        year(year_month) <= input$year_range[2]
      ) %>%
      ggplot(aes(x = year_month, y = n_messages, color = status)) +
      geom_line() +
      labs(
        title = "Email Activity Over Time by Role",
        x = "Time",
        y = "Emails sent"
      ) +
      theme_minimal()
  })
  
  output$crisisZoomPlot <- renderPlot({
    monthly_volume %>%
      filter(year(year_month) == 2001) %>%
      ggplot(aes(x = year_month, y = n_messages)) +
      geom_line() +
      geom_vline(data = event_dates,
                 aes(xintercept = date),
                 linetype = "dashed", color = "red") +
      labs(
        title = "Email Activity During the 2001 Crisis",
        x = "Time",
        y = "Emails sent"
      ) +
      theme_minimal()
  })
  
  output$wordFreqPlot <- renderPlot({
    email_words %>%
      filter(status == input$content_role) %>%
      count(word, sort = TRUE) %>%
      slice_max(n, n = input$n_words) %>%
      ggplot(aes(x = reorder(word, n), y = n)) +
      geom_col(fill = "darkgreen") +
      coord_flip() +
      labs(
        title = paste("Most Frequent Words –", input$content_role),
        x = "Word",
        y = "Frequency"
      ) +
      theme_minimal()
  })
  
  output$wordTable <- renderTable({
    email_words %>%
      filter(status == input$content_role) %>%
      count(word, sort = TRUE) %>%
      slice_max(n, n = input$n_words)
  })
}

shinyApp(ui = ui, server = server)

