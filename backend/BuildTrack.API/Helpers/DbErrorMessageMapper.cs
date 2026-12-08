using System;
using System.Linq;

namespace BuildTrack.API.Helpers;

public static class DbErrorMessageMapper
{

    private static readonly string[] SqlErrorIndicators =
    {
        "constraint",
        "conflicted",
        "cannot insert",
        "violation of",
        "cannot be null",
        "syntax error",
        "invalid column",
        "invalid object name",
        "arithmetic overflow",
        "string or binary data would be truncated",
        "was deadlocked",
        "permission was denied",
        "cannot open database",
        "login failed",
        "conversion failed",
        "sqlexception"
    };

    public static string Friendly(string? message)
    {
        if (string.IsNullOrEmpty(message))
            return "A database error occurred. Please try again.";

        if (message.Contains("UNIQUE KEY constraint", StringComparison.OrdinalIgnoreCase) ||
            message.Contains("duplicate key", StringComparison.OrdinalIgnoreCase))
        {
            if (message.Contains("Phone", StringComparison.OrdinalIgnoreCase) || message.Contains("PhoneNumber", StringComparison.OrdinalIgnoreCase))
                return "This mobile number is already registered. Please log in or use another mobile number.";
            if (message.Contains("Email", StringComparison.OrdinalIgnoreCase))
                return "This email address is already registered. Please log in or use another email.";
            return "An account with these details already exists. Please log in.";
        }

        // Delete-side violation: a row can't be deleted because other rows still reference it.
        // This is different SQL Server wording from "FOREIGN KEY constraint" (insert/update-side),
        // so it gets its own case rather than being merged with it.
        if (message.Contains("REFERENCE constraint", StringComparison.OrdinalIgnoreCase))
            return "This record can't be deleted because related data (e.g. workers, vehicles, invoices) still references it. Remove or reassign that data first.";

        if (message.Contains("FOREIGN KEY constraint", StringComparison.OrdinalIgnoreCase))
            return "The selected record or location reference is invalid. Please refresh and try again.";

        if (message.Contains("Timeout", StringComparison.OrdinalIgnoreCase) ||
            message.Contains("connection", StringComparison.OrdinalIgnoreCase))
            return "Service is temporarily busy. Please try again in a few moments.";


        if (LooksLikeSqlError(message))
            return "Unable to complete the request. Please check your inputs and try again.";

        return message;
    }

    private static bool LooksLikeSqlError(string message)
    {
        return SqlErrorIndicators.Any(indicator => message.Contains(indicator, StringComparison.OrdinalIgnoreCase));
    }
}
