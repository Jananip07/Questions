package com.ctfprank;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.ZoneOffset;
import java.time.format.DateTimeFormatter;

/**
 * Immutable representation of a row in quiz_submissions.
 */
public record Submission(
        long id,
        String participantName,
        String favouritePerson,
        String favouriteFood,
        String bestFriend,
        String dreamDestination,
        String secretTalent,
        String irritatingPerson,
        String biggestDream,
        String submittedAt
) {

    private static final DateTimeFormatter ISO_UTC = DateTimeFormatter.ISO_OFFSET_DATE_TIME;

    public static Submission fromResultSet(ResultSet rs) throws SQLException {
        Timestamp ts = rs.getTimestamp("submitted_at");
        String formattedTime = ts != null
                ? ts.toInstant().atOffset(ZoneOffset.UTC).format(ISO_UTC)
                : "";
        return new Submission(
                rs.getLong("id"),
                rs.getString("participant_name"),
                rs.getString("favourite_person"),
                rs.getString("favourite_food"),
                rs.getString("best_friend"),
                rs.getString("dream_destination"),
                rs.getString("secret_talent"),
                rs.getString("irritating_person"),
                rs.getString("biggest_dream"),
                formattedTime
        );
    }

    public String toJson() {
        return "{"
                + "\"id\":" + id + ","
                + "\"participantName\":" + JsonUtil.quote(participantName) + ","
                + "\"favouritePerson\":" + JsonUtil.quote(favouritePerson) + ","
                + "\"favouriteFood\":" + JsonUtil.quote(favouriteFood) + ","
                + "\"bestFriend\":" + JsonUtil.quote(bestFriend) + ","
                + "\"dreamDestination\":" + JsonUtil.quote(dreamDestination) + ","
                + "\"secretTalent\":" + JsonUtil.quote(secretTalent) + ","
                + "\"irritatingPerson\":" + JsonUtil.quote(irritatingPerson) + ","
                + "\"biggestDream\":" + JsonUtil.quote(biggestDream) + ","
                + "\"submittedAt\":" + JsonUtil.quote(submittedAt)
                + "}";
    }
}
